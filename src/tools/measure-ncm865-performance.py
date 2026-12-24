"""Measure one interface after the PowerShell runner selects its route."""

import argparse
import json
import math
import re
import socket
import subprocess
import sys
import threading
import time
from statistics import median

CREATE_NO_WINDOW = subprocess.CREATE_NO_WINDOW


def route_sampler(ip):
    return (
        f"$r=Find-NetRoute -RemoteIPAddress '{ip}' | Where-Object DestinationPrefix;"
        f"$a=Get-NetTCPConnection -RemoteAddress '{ip}' -RemotePort 8080 -State Established -ErrorAction SilentlyContinue;"
        "$i=@($a | Group-Object LocalAddress | ForEach-Object {Get-NetIPAddress -IPAddress $_.Name | Select-Object -ExpandProperty InterfaceIndex});"
        "[pscustomobject]@{route=$r.InterfaceIndex;tcp=@($i);count=@($a).Count}|ConvertTo-Json -Compress"
    )


def sample(stop, seen, ps):
    while not stop.wait(2):
        try:
            result = subprocess.run(
                ["powershell", "-NoProfile", "-Command", ps], capture_output=True,
                text=True, creationflags=CREATE_NO_WINDOW, timeout=10,
            )
            item = json.loads(result.stdout)
            if item["count"]:
                seen.append(item)
        except (ValueError, subprocess.TimeoutExpired):
            pass

def speedtest(index):
    from selenium import webdriver
    from selenium.webdriver.common.by import By
    from selenium.webdriver.support.ui import WebDriverWait

    opts = webdriver.FirefoxOptions()
    opts.add_argument("-headless")
    opts.set_preference("network.dns.disableIPv6", True)
    ip = socket.gethostbyname("lifespeedtest.life.net.br")
    ps = route_sampler(ip)
    d = webdriver.Firefox(options=opts)
    seen = []
    stop = threading.Event()
    monitor = None
    try:
        d.set_page_load_timeout(30)
        d.set_window_size(1366, 900)
        wait = WebDriverWait(d, 20)
        d.get("https://www.speedtest.net/")
        for b in d.find_elements(By.XPATH, "//button[normalize-space()='Continue' or normalize-space()='Accept All']"):
            if b.is_displayed():
                b.click()
                break
        change = wait.until(lambda d: next((e for e in d.find_elements(By.XPATH,"//button[normalize-space()='Change Server']") if e.is_displayed()),None))
        if "Life Tecnologia" not in d.find_element(By.TAG_NAME,"body").text:
            change.click()
            search = wait.until(lambda d: next((e for e in d.find_elements(By.CSS_SELECTOR,"input:not([type=hidden])") if e.is_displayed()),None))
            search.send_keys("Life Tecnologia")
            wait.until(lambda d: next((e for e in d.find_elements(By.XPATH,"//*[normalize-space()='Life Tecnologia']") if e.is_displayed()),None)).click()
        wait.until(lambda d: "Life Tecnologia" in d.find_element(By.TAG_NAME,"body").text)
        start = wait.until(lambda d: d.find_element(By.CSS_SELECTOR,"button[aria-label*='start speed test'][aria-label*='multi']"))
        monitor = threading.Thread(target=sample, args=(stop, seen, ps))
        monitor.start()
        start.click()
        WebDriverWait(d,70).until(lambda d: re.search(r'/result/\d+',d.current_url))
        wait.until(lambda d: bool(re.search(r'Upload Mbps\s+\d',d.find_element(By.TAG_NAME,"body").text,re.I)))
        body = d.find_element(By.TAG_NAME,"body").text
        if "Life Tecnologia" not in body:
            raise RuntimeError("unexpected Speedtest server")
        down = float(re.search(r'Download Mbps\s+([\d.]+)',body,re.I)[1])
        up = float(re.search(r'Upload Mbps\s+([\d.]+)',body,re.I)[1])
        latency = re.search(r'Ping ms\s+(\d+)\s+(\d+)\s+(\d+)',body,re.I)
        if not latency:
            raise RuntimeError("missing latency")
        stop.set()
        monitor.join()
        if not any(x["count"] >= 4 for x in seen) or not all(
            x["route"] == index and x["tcp"] == [index] for x in seen
        ):
            raise RuntimeError("interface not verified")
        return {
            "browser": "Firefox", "version": d.capabilities["browserVersion"],
            "download": down, "upload": up, "latencies": [int(value) for value in latency.groups()],
            "tcp": max(row["count"] for row in seen),
            "time": time.strftime("%Y-%m-%d %H:%M:%S"),
        }
    finally:
        stop.set()
        if monitor:
            monitor.join()
        d.quit()
def cfbench(index, executable):
    seen = []
    stop = threading.Event()
    with subprocess.Popen(
        [executable, "--ipv4", "--no-metadata", "--json"],
        stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True,
        creationflags=CREATE_NO_WINDOW,
    ) as process:
        sample_command = (
            f"$connections=@(Get-NetTCPConnection -OwningProcess {process.pid} -State Established "
            "-ErrorAction SilentlyContinue | Where-Object {$_.RemoteAddress -match '^\\d+\\.'});"
            "if(!$connections.Count){return};"
            "$tcp=@($connections | Select-Object -ExpandProperty LocalAddress -Unique | "
            "ForEach-Object {Get-NetIPAddress -IPAddress $_ | Select-Object -ExpandProperty InterfaceIndex});"
            "$route=@($connections | Select-Object -ExpandProperty RemoteAddress -Unique | "
            "ForEach-Object {Find-NetRoute -RemoteIPAddress $_ | Where-Object DestinationPrefix | Select-Object -ExpandProperty InterfaceIndex});"
            "[pscustomobject]@{route=@($route | Select-Object -Unique);tcp=@($tcp | Select-Object -Unique);count=$connections.Count}|ConvertTo-Json -Compress"
        )
        monitor = threading.Thread(target=sample, args=(stop, seen, sample_command))
        monitor.start()
        try:
            output, _ = process.communicate(timeout=240)
        except subprocess.TimeoutExpired:
            process.kill()
            process.communicate()
            raise
        finally:
            stop.set()
            monitor.join()
        if process.returncode:
            raise RuntimeError(f"cfbench exit code {process.returncode}")
    if not seen or not all(row["route"] == [index] and row["tcp"] == [index] for row in seen):
        raise RuntimeError("interface not verified")
    result = json.loads(output)
    if result["failures"]:
        raise RuntimeError("cfbench reported an incomplete run")
    summary = result["summary"]
    return {
        "browser": "cfbench", "version": result["client"]["version"],
        "download": summary["download_bps"] / 1e6, "upload": summary["upload_bps"] / 1e6,
        "latencies": [summary[name] for name in (
            "unloaded_latency_ms", "download_loaded_latency_ms", "upload_loaded_latency_ms",
        )],
        "time": time.strftime("%Y-%m-%d %H:%M:%S"),
        "tcp": max(row["count"] for row in seen),
    }


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--interface-index", type=int, required=True)
    parser.add_argument("--rounds", type=int, default=3)
    parser.add_argument("--cfbench", help="Use this cfbench executable instead of Firefox.")
    args = parser.parse_args()
    if args.interface_index < 1 or args.rounds < 1:
        parser.error("interface index and rounds must be positive")
    rows = []
    for _ in range(args.rounds * 2):
        try:
            result = cfbench(args.interface_index, args.cfbench) if args.cfbench else speedtest(args.interface_index)
            numbers = [result["download"], result["upload"], *result["latencies"]]
            if not all(math.isfinite(value) and value >= 0 for value in numbers):
                raise RuntimeError("invalid measurement")
        except (OSError, RuntimeError, TypeError, ValueError, KeyError, subprocess.TimeoutExpired) as exc:
            print(f"Rejected round: {exc}", file=sys.stderr)
            continue
        except Exception as exc:
            print(f"Rejected round: {type(exc).__name__}", file=sys.stderr)
            continue
        result["interface_index"] = args.interface_index
        print(json.dumps(result), flush=True)
        rows.append(result)
        if len(rows) == args.rounds:
            print(json.dumps({
                "interface_index": args.interface_index,
                "summary": {
                    "rounds": len(rows),
                    "download": median(row["download"] for row in rows),
                    "upload": median(row["upload"] for row in rows),
                    "latencies": [median(values) for values in zip(*(row["latencies"] for row in rows))],
                },
            }), flush=True)
            return 0
    return 2


if __name__ == "__main__":
    sys.exit(main())
