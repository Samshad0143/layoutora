# Security Policy

## What Layoutora is, from a security point of view

Layoutora is a set of local Markdown instruction files for coding
agents, plus a Flutter examples app and a small check script. By
design:

- **No backend.** There is no server, API, or cloud component.
- **No telemetry.** Nothing phones home, tracks usage, or collects
  analytics.
- **No account or API key** is required by Layoutora itself.
- **Scripts are local and read-only.** `scripts/check_skill.py` uses
  only the Python standard library, makes no network calls, and does
  not modify any files. You are encouraged to read it before running
  it — it is short.
- **The examples app** is a self-contained Flutter demo with sample
  content. It is a design reference, not production software; review
  and adapt any code you copy into your own app, as you would with any
  sample code.

Because a skill is instructions that an agent follows, the realistic
security concerns are things like: instructions that could trick an
agent into unsafe actions, example code with an unsafe pattern people
might copy, or a script behaving differently from what is documented
here. Reports about any of these are welcome and taken seriously.

## Reporting a vulnerability

Please report security issues **privately**, not in a public issue.

Use GitHub's private vulnerability reporting for this repository:
go to the repository's **Security** tab and choose
**"Report a vulnerability"** to open a private security advisory
(the exact wording may vary; check GitHub's current documentation if
you cannot find it).

In your report, please include:

- a description of the issue and why you believe it is a security
  problem,
- the file(s) involved and, if relevant, the agent and version you
  observed it with,
- steps to reproduce, or a minimal example,
- any suggested fix, if you have one.

Please do not include real credentials, keys, or personal data in a
report.

## What to expect

This is a small project maintained by Sam, so there is no guaranteed
response time. Reports will be read, assessed honestly, and — where the
issue is confirmed — fixed in the repository with credit to the
reporter if they wish. Please allow a reasonable opportunity to fix an
issue before disclosing it publicly.

## Supported versions

Only the latest released version is supported with security fixes.
v0.1.0 is currently unreleased; this policy applies from the first
public release onward.
