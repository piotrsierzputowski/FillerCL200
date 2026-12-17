"""Digital twin link test no. 2 - PC side (UDP).

PLC program worker_twinUdpTest (FL1, branch twin-simulation, SysSocket library) sends
a datagram "PLC;<counter>;<TIME ms>" every 100 ms to 127.0.0.1:5020.
This script prints what arrives, measures the interval and replies "TWIN;<n>;<counter>"
to the sender address. In the PLC the reply is visible in worker_twinUdpTest.sLastRx.

Run:  python twin_udp_server.py [port]   (Ctrl+C to stop)
"""
import socket
import sys
import time

PORT = int(sys.argv[1]) if len(sys.argv) > 1 else 5020


def main():
    sys.stdout.reconfigure(line_buffering=True)
    sock = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
    sock.bind(("0.0.0.0", PORT))
    sock.settimeout(5.0)
    print(f"Waiting for UDP datagrams from the PLC on port {PORT} ...")
    n = 0
    t_last = None
    intervals = []
    sender = None
    while True:
        try:
            data, addr = sock.recvfrom(2048)
        except socket.timeout:
            print("No data for 5 s")
            continue
        except ConnectionResetError:
            # Windows: ICMP port unreachable from an earlier reply
            continue
        if addr != sender:
            print(f"Datagrams from: {addr}")
            sender = addr
        now = time.perf_counter()
        if t_last is not None:
            intervals.append((now - t_last) * 1000)
        t_last = now
        n += 1
        text = data.decode("ascii", "replace").strip()
        parts = text.split(";")
        counter = parts[1] if len(parts) > 1 else "?"
        sock.sendto(f"TWIN;{n};{counter}".encode("ascii"), addr)
        if n % 10 == 0 and intervals:
            print(f"rx {n:6d}  last='{text}'  interval avg {sum(intervals)/len(intervals):6.1f} ms"
                  f"  min {min(intervals):6.1f}  max {max(intervals):6.1f}")
            intervals.clear()


if __name__ == "__main__":
    try:
        main()
    except KeyboardInterrupt:
        pass
