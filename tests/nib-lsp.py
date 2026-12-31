"""Check that the pinned nib server completes an LSP session."""
import json
import queue
import subprocess
import sys
import tempfile
import threading
from pathlib import Path


def read_messages(stream, messages):
    try:
        while True:
            headers = {}
            while True:
                line = stream.readline()
                if not line:
                    return
                if line in (b"\r\n", b"\n"):
                    break
                key, value = line.decode("ascii").split(":", 1)
                headers[key.lower()] = value.strip()
            size = int(headers["content-length"])
            body = stream.read(size)
            if len(body) != size:
                raise RuntimeError("Incomplete LSP message")
            messages.put(json.loads(body))
    except Exception as error:
        messages.put(error)


def main():
    with tempfile.TemporaryDirectory() as directory:
        server = subprocess.Popen(
            [sys.argv[1], "lsp"],
            stdin=subprocess.PIPE,
            stdout=subprocess.PIPE,
            stderr=None,
        )
        messages = queue.Queue()
        threading.Thread(
            target=read_messages, args=(server.stdout, messages), daemon=True
        ).start()

        def send(message):
            body = json.dumps({"jsonrpc": "2.0", **message}).encode()
            server.stdin.write(f"Content-Length: {len(body)}\r\n\r\n".encode() + body)
            server.stdin.flush()

        def response(request_id):
            while True:
                message = messages.get(timeout=45)
                if isinstance(message, Exception):
                    raise message
                if message.get("id") == request_id and "method" not in message:
                    if "error" in message:
                        raise RuntimeError(message["error"])
                    return message.get("result")
                if "method" in message and "id" in message:
                    send({"id": message["id"], "result": None})

        try:
            send({
                "id": 1,
                "method": "initialize",
                "params": {
                    "processId": None,
                    "rootUri": Path(directory).as_uri(),
                    "capabilities": {},
                },
            })
            result = response(1)
            assert "capabilities" in result, result
            send({"method": "initialized", "params": {}})
            send({"id": 2, "method": "shutdown", "params": None})
            response(2)
            send({"method": "exit"})
            assert server.wait(timeout=15) == 0
        finally:
            if server.poll() is None:
                server.kill()
                server.wait()


if __name__ == "__main__":
    main()
