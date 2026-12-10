import collections

procs = [
    {"id": 1, "arrival": 0, "burst": 5},
    {"id": 2, "arrival": 1, "burst": 3},
    {"id": 3, "arrival": 2, "burst": 1},
    {"id": 4, "arrival": 4, "burst": 2},
]


def report(name, sched):
    print(name)
    sched = sorted(sched, key=lambda p: p["id"])
    ws, ts, rs = [], [], []
    for p in sched:
        w = p["finish"] - p["arrival"] - p["burst"]
        t = p["finish"] - p["arrival"]
        r = p["start"] - p["arrival"]
        ws.append(w)
        ts.append(t)
        rs.append(r)
        print(f'  P{p["id"]}: start={p["start"]} finish={p["finish"]}  '
              f'W={w} T={t} R={r}')
    n = len(sched)
    print(f'  Середнє: W={sum(ws) / n:.2f}  T={sum(ts) / n:.2f}  '
          f'R={sum(rs) / n:.2f}')


def fcfs():
    out, time = [], 0
    for p in procs:
        time = max(time, p["arrival"])
        out.append({"id": p["id"], "arrival": p["arrival"],
                    "burst": p["burst"], "start": time,
                    "finish": time + p["burst"]})
        time += p["burst"]
    report("FCFS", out)


def sjf():
    left = list(procs)
    out, time = [], 0
    while left:
        ready = [p for p in left if p["arrival"] <= time]
        if not ready:
            time = min(p["arrival"] for p in left)
            ready = [p for p in left if p["arrival"] <= time]
        p = min(ready, key=lambda x: (x["burst"], x["id"]))
        out.append({"id": p["id"], "arrival": p["arrival"],
                    "burst": p["burst"], "start": time,
                    "finish": time + p["burst"]})
        time += p["burst"]
        left.remove(p)
    report("SJF (невитискальний)", out)


def rr(q=2):
    out = {p["id"]: {"id": p["id"], "arrival": p["arrival"],
                     "burst": p["burst"]} for p in procs}
    rem = {p["id"]: p["burst"] for p in procs}
    start = {}
    finish = {}
    queue = collections.deque()
    arrived = 0
    time = 0
    done = set()

    while len(done) < len(procs):
        while arrived < len(procs) and procs[arrived]["arrival"] <= time:
            queue.append(procs[arrived])
            arrived += 1
        if not queue:
            time = procs[arrived]["arrival"]
            continue
        p = queue.popleft()
        if p["id"] not in start:
            start[p["id"]] = time
        run = min(rem[p["id"]], q)
        rem[p["id"]] -= run
        time += run
        while arrived < len(procs) and procs[arrived]["arrival"] <= time:
            queue.append(procs[arrived])
            arrived += 1
        if rem[p["id"]] == 0:
            finish[p["id"]] = time
            done.add(p["id"])
        else:
            queue.append(p)

    sched = []
    for p in procs:
        out[p["id"]]["start"] = start[p["id"]]
        out[p["id"]]["finish"] = finish[p["id"]]
        sched.append(out[p["id"]])
    report(f"Round-Robin (q={q})", sched)


if __name__ == "__main__":
    fcfs()
    sjf()
    rr()
