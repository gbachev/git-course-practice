# git-course-practice

Practice material for the course *Git and GitHub: From First Commit to Team Workflows* on [gbachev.com](https://gbachev.com).

## What is here

- `scripts/` holds the practice scripts from the lessons. Each script builds a small throwaway repository under `~/git-practice/`, with a fixed history, so your hashes match the ones in the lesson. The same scripts are printed in the lessons.
- `site/` is a small sample site. The course uses it in *Forks and the upstream Remote* and *Contributing to Open Source*.

## Running a practice script

The scripts run in a terminal with Bash: Terminal on macOS, a shell on Linux, Git Bash on Windows.

```bash
bash scripts/merge-practice.sh
cd ~/git-practice/merge-practice
```

A script refuses to run when its folder already exists. It never deletes anything itself; to start over, delete the folder it names and run it again.

## Pull requests

Fork this repository and open your practice pull requests against **your own fork**. See [CONTRIBUTING.md](CONTRIBUTING.md).
