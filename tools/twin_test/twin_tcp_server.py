"""Digital twin link test - PC side (TCP server).

PLC program worker_twinTest (FL1, branch twin-simulation) connects as a TCP client
to 127.0.0.1:5020 and sends a line "PLC;<counter>;<TIME ms>" every 100 ms.
This server prints what arrives, measures the interval and replies "TWIN;<n>;<counter>".
In the PLC the reply is visible in worker_twinTest.sLastRx.

Run:  python twin_tcp_server.py [port]   (Ctrl+C to stop)
"""
import socket
import sys
import time

PORT = int(sys.argv[1]) if len(sys.argv) > 1 else 5020


def serve(conn, addr):
    print(f"Connected: {addr}")
    buf = b""
    n = 0
    t_last = None
    intervals = []
    conn.settimeout(5.0)
    while True:
        try:
            data = conn.recv(4096)
        except socket.timeout:
            print("No data for 5 s")
            continue
        if not data:
            print("PLC closed the connection")
            return
        buf += data
        while b"\n" in buf:
            line, buf = buf.split(b"\n", 1)
            text = line.decode("ascii", "replace").strip()
            now = time.perf_counter()
            if t_last is not None:
                intervals.append((now - t_last) * 1000)
            t_last = now
            n += 1
            parts = text.split(";")
            counter = parts[1] if len(parts) > 1 else "?"
            conn.sendall(f"TWIN;{n};{counter}\n".encode("ascii"))
            if n % 10 == 0 and intervals:
                print(f"rx {n:6d}  last='{text}'  interval avg {sum(intervals)/len(intervals):6.1f} ms"
                      f"  min {min(intervals):6.1f}  max {max(intervals):6.1f}")
                intervals.clear()


def main():
    sys.stdout.reconfigure(line_buffering=True)
    srv = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
    srv.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
    srv.bind(("0.0.0.0", PORT))
    srv.listen(1)
    print(f"Waiting for the PLC on port {PORT} ...")
    while True:
        conn, addr = srv.accept()
        with conn:
            try:
                serve(conn, addr)
            except ConnectionError as e:
                print(f"Connection lost: {e}")


if __name__ == "__main__":
    try:
        main()
    except KeyboardInterrupt:
        pass
