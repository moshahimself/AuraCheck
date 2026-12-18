# AuraCheck · Ultimate campus edition

Would three workouts make up for waving at a stranger by accident? Yes. Three workouts add 150 points and one awkward moment costs 101. The extra point is for the eye contact. This weekly game is for fun and has no bearing on grades.

## Run in PowerShell

Open the folder containing Dockerfile with Docker Desktop running in Linux container mode. The first build needs internet. Docker supplies GCC and Python.

```powershell
docker build -t auracheck:v1 .
docker run --rm auracheck:v1 ./aura 2 1 1 3 4 1
docker run --rm auracheck:v1 sh test.sh
docker run --rm auracheck:v1 sh test-web.sh
docker run --rm -p 127.0.0.1:8080:8080 auracheck:v1
```

Open http://127.0.0.1:8080 and enter the same six numbers. Press Check my aura. Stop the server with Ctrl+C. If the port is busy, change the first 8080 to 8081 and open port 8081 instead.

## Scoring

Each argument is a weekly whole count of 0 through 100. Start at 1,000. Multiply each count by its weight and add the results. At least 1,000 passes.

| Position | Event | Points each |
|---|---|---:|
| 1 | Assignment submitted early | +150 |
| 2 | Friend invited out | +75 |
| 3 | Date planned | +100 |
| 4 | Workout | +50 |
| 5 | Full €5 saved | +25 |
| 6 | Awkward moment | −101 |

The demo gives 1000 + 300 + 75 + 100 + 150 + 100 − 101 = **1624**. That is Main Character, PASS, with 876 to Campus Celebrity.

| Minimum | Rank |
|---|---|
| Below zero | Certified NPC |
| 0 | Aura Bankrupt |
| 500 | Background Character |
| 1000 | Decent Human |
| 1500 | Main Character |
| 2500 | Campus Celebrity |
| 4000 | Aura Merchant |
| 6000 | Final Boss |

## How it works

The Dockerfile compiles aura.c and copies the binary into a Python runtime running as an unprivileged user. GET / serves index.html. The form sends six comma-separated counts to POST /score. server.py passes the values as individual arguments to the C executable without a shell. C returns JSON containing score, rank, status, next and gap. The highest rank returns null for next and zero for gap. Invalid counts give exit code 2 or HTTP 400. No database or score history is used.

## Tests and automation

Both shell scripts run Python checks inside the image. test.sh checks each cutoff at one below, exactly on and one above, then every weight at 100 and invalid inputs. test-web.sh starts its own temporary server and checks the page, two calculations, three bad requests and a missing route. Expected totals are 35 and 7. A failed assertion produces a nonzero exit. The two workflows in .github/workflows build and test independently on pushes and pull requests. Check both logs under GitHub Actions after pushing.

## Kubernetes demo

Use a dedicated local Minikube profile. Load the image after building it. The manifests deliberately use the local image only. A Job runs the fixed example once. The CronJob repeats it on Sundays at 18:00 Berlin time. Neither collects live student data.

```powershell
minikube start -p auracheck --driver=docker
minikube -p auracheck image load auracheck:v1
kubectl --context auracheck apply -f Job.yaml -f CronJob.yaml
kubectl --context auracheck wait --for=condition=complete job/aura-demo --timeout=120s
kubectl --context auracheck logs job/aura-demo
kubectl --context auracheck get cronjob aura-weekly
kubectl --context auracheck create job aura-preview --from=cronjob/aura-weekly
kubectl --context auracheck wait --for=condition=complete job/aura-preview --timeout=120s
kubectl --context auracheck logs job/aura-preview
```

Both logs should show 1624. If the image is missing, repeat the image load and inspect pods with kubectl --context auracheck describe pods. Clean up before repeating the demo.

```powershell
kubectl --context auracheck delete job aura-demo aura-preview
kubectl --context auracheck delete cronjob aura-weekly
minikube stop -p auracheck
```

## Acknowledgement

The assignment requirements came from Constructor University's Week 11 project slides. The student proposed an aura pass calculator and chose the six-category version. OpenAI ChatGPT assisted with scoring design and generated the initial C program, web interface, container configuration, Kubernetes manifests, workflows, tests and documentation.
