"""用最小 RESP 协议客户端清理 travel 图片相关缓存（无需 redis-cli）。

用法（在服务器上执行）：python3 redis_purge.py <password> [db]
"""
import socket
import sys

HOST, PORT = "127.0.0.1", 6379
PWD = sys.argv[1]
DB = int(sys.argv[2]) if len(sys.argv) > 2 else 0


def enc(*args):
    out = f"*{len(args)}\r\n".encode()
    for a in args:
        b = str(a).encode()
        out += b"$" + str(len(b)).encode() + b"\r\n" + b + b"\r\n"
    return out


class Cli:
    def __init__(self):
        self.s = socket.create_connection((HOST, PORT), timeout=10)
        self.f = self.s.makefile("rb")

    def cmd(self, *args):
        self.s.sendall(enc(*args))
        return self.read()

    def read(self):
        line = self.f.readline()
        t, rest = line[:1], line[1:].rstrip(b"\r\n")
        if t in (b"+", b":"):
            return rest.decode()
        if t == b"-":
            return "ERR " + rest.decode()
        if t == b"$":
            n = int(rest)
            if n == -1:
                return None
            data = self.f.read(n + 2)[:-2]
            return data.decode("utf-8", "replace")
        if t == b"*":
            n = int(rest)
            if n == -1:
                return None
            return [self.read() for _ in range(n)]
        return None


def main():
    c = Cli()
    print("AUTH:", c.cmd("AUTH", PWD))
    print("SELECT:", c.cmd("SELECT", DB))
    size = c.cmd("DBSIZE")
    print("DBSIZE:", size)

    patterns = ["*attraction*", "*city*", "*cityList*", "*restaurant*", "*note*", "*route*"]
    seen = set()
    for p in patterns:
        keys = c.cmd("SCAN", 0, "MATCH", p, "COUNT", 1000)
        if not isinstance(keys, list) or len(keys) < 2:
            continue
        batch = keys[1] or []
        for k in batch:
            seen.add(k)
    print(f"命中缓存键 {len(seen)} 个（预览前 10）:", list(seen)[:10])

    deleted = 0
    for k in seen:
        r = c.cmd("DEL", k)
        if r.isdigit():
            deleted += int(r)
    print("DELETED:", deleted)
    print("DBSIZE after:", c.cmd("DBSIZE"))


if __name__ == "__main__":
    main()
