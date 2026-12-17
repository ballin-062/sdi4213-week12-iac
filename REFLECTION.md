# Week 12 Reflection

**1. Declarative vs. imperative infrastructure management**

Imperative management is a list of commands that must run in the right order: `docker network create`, then
`docker run` with the right flags, and so on. The result depends on what already exists, so running the script twice
can fail or create duplicates. Declarative management describes the end state instead: one network, three
containers, one volume, these ports. OpenTofu compares that description with what exists and works out the steps
itself. Running `tofu apply` again on an unchanged environment does nothing, which is what makes it repeatable.

**2. The role of OpenTofu state**

State is OpenTofu's record of which real objects it manages and how they map to resources in the configuration
(for example, that `docker_container.db` is the container with a particular ID). Every `plan` compares three things:
the configuration, the state, and the real Docker objects. Drift detection only works because of state. When I
deleted the database container by hand, state still said it should exist, so the plan proposed recreating it.
`tofu state list` and `tofu show` let me inspect that record directly.

**3. Why the PostgreSQL data survived removing the container**

The data lived in `docker_volume.postgres_data`, a separate resource with its own lifecycle. `docker rm -f` removed
only the container. When `tofu apply` recreated it, the new container mounted the same named volume and found the
existing database files, so the `milestone` row was still there. The container is disposable compute; the volume is
the persistent storage. Only the final `tofu destroy`, which also removes the volume, deleted the data.

**4. Why a sensitive variable can still be a security concern in local state**

`sensitive = true` only hides the value in CLI output such as `plan`, `apply` and `output`. OpenTofu still needs the
real value to manage the resource, so the password is written in plain text to `terraform.tfstate`, here inside the
container's `env` attribute. Anyone who can read the state file can read the password. That is why `*.tfstate` and
`terraform.tfvars` are git-ignored, and why real teams use an encrypted remote backend (OpenTofu also supports native
state encryption) and a secrets manager rather than local files.

**5. What `tofu plan` showed after changing `web_port`, and why reviewing it matters**

The plan showed that `docker_container.web` must be **replaced** (`-/+ destroy and then create replacement`) because
a published port cannot be changed on a running Docker container (the `ports` attribute is marked "forces
replacement"). The `portal_url` output changed to the new port. Nothing else was affected. Reviewing the plan first
shows exactly what will be destroyed. In this lab that was a stateless web container, but the same kind of change
on a database container without a separate volume would have meant data loss. The plan is where you catch that
before it happens.
