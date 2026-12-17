# Week 12 Runbook (Linux)

The four `.tf` / `.tfvars.example` files in this folder are the finished Part 4
versions. Do NOT copy them into the starter until Part 4: screenshots 03-05 must
show the untouched starter.

## 0. Repo + branch
```bash
cd ~/OUPI/Fall26/DevOps/week-12-proj/SDI4213_Week12_Student_Starter
echo ".venv/" >> .gitignore            # don't commit the venv
git init -b main && git add . && git commit -m "Week 12 starter"
gh repo create sdi4213-week12-iac --private --source=. --push
gh issue create --title "Week 12 IaC exercise" --body "Extend starter to Postgres + Adminer; drift, persistence, destroy."
git switch -c week12-iac-colin
```

## 1-3. Starter (screenshots 01-05)
```bash
tofu -version; docker version                      # 01-tools.png
cp terraform.tfvars.example terraform.tfvars
tofu fmt -recursive
tofu init                                          # 02-init.png
tofu validate && tofu plan                         # 03-validate-plan.png  (3 to add)
tofu apply                                         # read plan, type yes
xdg-open http://localhost:8080                     # 04-first-apply.png
docker ps; tofu output; tofu state list            # 05-state-list.png
```

## 4-6. Extend (screenshots 06-08)
```bash
cp ../../week12-completed/{main.tf,variables.tf,outputs.tf,terraform.tfvars.example} .
```
Append to your local `terraform.tfvars` (pick your own password):
```hcl
adminer_port      = 8081
postgres_db       = "helpdesk"
postgres_user     = "student"
postgres_password = "something-local-only"
```
```bash
tofu fmt -recursive && tofu validate && tofu plan  # 06: 5 to add, 0 to destroy
git add main.tf variables.tf outputs.tf terraform.tfvars.example
git commit -m "Add PostgreSQL, persistent volume, Adminer, outputs"
tofu apply
tofu output; docker ps                             # 07 (+ Adminer in browser)
```
Adminer login: System **PostgreSQL** (default is MySQL), Server `sdi4213-week12-db`,
plus user/password/db from tfvars. Then SQL command:
```sql
CREATE TABLE milestone (id integer PRIMARY KEY, note text);
INSERT INTO milestone VALUES (1, 'Week 12 persistence test');
SELECT * FROM milestone;                           -- 08-database-record.png
```

## 7-8. Drift + reconcile (screenshots 09-10)
```bash
docker rm -f sdi4213-week12-db                     # container only, NOT the volume
docker volume ls | grep pgdata                     # proves volume survived
tofu plan                                          # 09: 1 to add (docker_container.db)
tofu apply
docker ps                                          # 10: new container + row still in Adminer
```

## 9. Variable change (screenshot 11)
Set `web_port = 8088` in terraform.tfvars.
```bash
tofu plan      # web container shows -/+ "must be replaced": port mappings force replacement
tofu apply && tofu output                          # 11: portal at :8088
```

## 10-11. State + destroy (screenshot 12)
```bash
tofu state list; tofu show
tofu plan -destroy
tofu destroy                                       # 8 destroyed, incl. pgdata volume
docker ps; docker volume ls
```
Note: the images use keep_locally = true, so `docker images` will still list them. That's expected.

## Finish (screenshot 13)
```bash
git add evidence/ && git commit -m "Add Week 12 evidence screenshots"
git push -u origin week12-iac-colin
gh pr create --base main --title "Week 12: IaC with OpenTofu" --body "Closes #1"
```
Before pushing, run `git status` and make sure `terraform.tfvars`, `*.tfstate` and `.terraform/` are NOT staged.
