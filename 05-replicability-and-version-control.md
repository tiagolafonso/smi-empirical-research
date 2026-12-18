# 5. Replicability and version control

[← Presenting results](04-presenting-results.md) · [Contents](README.md) · [Next: Take-home messages and a task for your thesis →](06-take-home-and-thesis-task.md)

## A replication package someone else can run

```text
paper/
├─ README.md
├─ data/
│   ├─ raw/          (never edited)
│   └─ derived/
├─ code/
│   ├─ 00_master.do  (or main.R)
│   ├─ 01_clean.do
│   ├─ 02_estimate.do
│   └─ 03_figures.do
├─ output/  tables/  figures/
└─ renv.lock · LICENSE
```

1. **One master script runs everything,** from raw data to every table and figure. Tables and figures are produced by code, never copied by hand into Word.
2. **Raw data stay untouched** and, if they cannot be shared (IEA data, confidential microdata), the README gives exact instructions to obtain them. A small simulated file with the same structure lets others at least run the code.
3. **A README on the [Social Science Data Editors template](https://social-science-data-editors.github.io/template_README/)** (Vilhuber et al., 2022): data availability, software and versions, run time, and which code makes which table.
4. **Seeds set for everything random:** bootstrap, jackknife draws, simulations.
5. **Tested on a clean computer** — or by a colleague who did not write it.
6. **Archived with a DOI** (Zenodo, openICPSR) and kept under version control, as below.

A master script can be this short (a skeleton, to adapt):

```r
# main.R
renv::restore()          # installs the package versions recorded in renv.lock
set.seed(2026)
source("code/01_clean.R")
source("code/02_estimate.R")
source("code/03_figures.R")
```

In Stata, the equivalent `00_master.do` starts with `version`, `clear all` and `set seed`, sets one global with the project root (the only line another user changes) and calls the numbered do-files in order.

## Why version control?

```text
WITHOUT GIT                              WITH GIT
thesis.do                                e93c5aa  Table 3 as submitted   (tag: v1-submission)
thesis_final.do                          7b2d410  Drop 2008–09 as a robustness check
thesis_final_v2.do                       a1f3c9e  Add year fixed effects
thesis_final_v2_revised.do               3c08b17  Clean the IEA electricity data
thesis_final_v3_supervisor.do            91f2e04  First version of the model
thesis_FINAL_FINAL.do
thesis_FINAL_FINAL_2.do

Which one produced Table 3?
```

A repository is a project folder whose whole history is recorded: every change, who made it, when, and why. Any past version can be restored. Even working alone you gain a history, a way of knowing which code produced the submitted results, and a backup (Bryan, 2018).

## The basic vocabulary

| Term | Meaning |
| --- | --- |
| Repository | A project folder plus its full history. Local (your computer) or remote (GitHub, GitLab) |
| Commit | A snapshot of the project, with a message saying what changed and why |
| Branch | A parallel line of work: try something without touching the main version |
| Merge | Bring the changes of one branch into another |
| Clone | Download a full copy of a remote repository — history included — to your computer |
| Fork | Your own copy of someone else's repository, on GitHub. A GitHub feature, not a Git command |
| Pull request | A proposal to merge your changes into another repository, with review and discussion (a *merge request* on GitLab) |
| `.gitignore` | The list of files Git must not track: confidential raw data, large files, passwords |

## The everyday workflow: add, commit, push, pull

```mermaid
flowchart LR
    W["Working directory<br/>the files you edit"] -->|git add| S["Staging area<br/>changes for the next commit"]
    S -->|git commit| L["Local repository<br/>the history, on your computer"]
    L -->|git push| R["Remote repository<br/>GitHub or GitLab"]
    R -->|git pull| W
```

- `git pull` brings in your co-authors' changes (fetch + merge).
- `git clone` is for the first time only: it copies the whole repository to your computer.
- `git status` and `git diff` show what has changed at any moment.

Commit small and often, with a message that says why.

## Fork, clone, pull request: someone else's code

```mermaid
flowchart LR
    U["Original repository<br/>upstream, e.g. a replication package"] -->|fork| F["Your fork<br/>on your GitHub account"]
    F -->|git clone| C["Your computer<br/>a local clone"]
    C -->|git push| F
    F -->|pull request| U
    U -.->|git pull upstream main| C
```

**Clone** = a copy on your computer. **Fork** = a copy on your GitHub account. You will use them to:

- replicate a published paper from its replication package;
- suggest a fix to an R or Stata package;
- work on a co-author's or supervisor's code without write access.

## Branches: try a fork in the road without breaking main

```mermaid
gitGraph
    commit id: "First model"
    commit id: "Clean IEA data"
    branch robustness
    checkout robustness
    commit id: "Drop 2008-09"
    checkout main
    branch ppml-test
    checkout ppml-test
    commit id: "Try PPML"
    checkout main
    merge robustness
    commit id: "Table 3 as submitted" tag: "v1.0.0"
```

```bash
git switch -c robustness    # create a branch and move to it
git add .                   # work as usual: add, commit
git commit -m "Drop 2008-09 as a robustness check"
git switch main             # go back to the main line
git merge robustness        # bring the changes in
```

Each forking path of [page 2](02-stages-of-empirical-research.md#the-garden-of-forking-paths) can be a branch, and the history shows which ones you tried — including the abandoned ones, like `ppml-test` above.

## Ten commands

| Command | What it does |
| --- | --- |
| `git init` | start a repository in the current folder |
| `git clone <url>` | copy a remote repository to your computer |
| `git status` | what has changed since the last commit? |
| `git add <file>` | stage a change for the next commit |
| `git commit -m "why"` | record a snapshot with a message |
| `git log --oneline` | see the history |
| `git diff` | see exactly what changed, line by line |
| `git pull` | bring in changes from the remote |
| `git push` | send your commits to the remote |
| `git switch -c <name>` | create a branch and move to it |

No terminal needed: RStudio's Git pane (set it up with `usethis::use_git()` and `usethis::use_github()`), GitHub Desktop or VS Code do the same with buttons.

### Good practice for research

- Commit small and often; the message says why.
- One repository per paper or thesis chapter.
- Keep confidential or very large data out with `.gitignore`; share data through a DOI or with access instructions.
- Tag the version you submit.
- Archive the release on Zenodo for a DOI, with a README saying how to reproduce each table.

## Try it: your first repository in ten minutes

1. Create an account at [github.com](https://github.com) and install Git (on Windows, Git for Windows) or [GitHub Desktop](https://desktop.github.com).
2. On GitHub, create an **empty** repository called `my-first-repo` (no README, so the first push is not refused).
3. In a terminal (Git Bash, or the Terminal tab in RStudio):

   ```bash
   mkdir my-first-repo
   cd my-first-repo
   git init -b main
   echo "# My first repository" > README.md
   git add README.md
   git commit -m "Add README"
   git remote add origin https://github.com/<your-username>/my-first-repo.git
   git push -u origin main
   ```

4. Change the README, then `git status`, `git diff`, `git commit -am "Describe the data"`, `git log --oneline` and `git push`.
5. Mark a version: `git tag -a v1.0.0 -m "First version"` and `git push --tags`.

GitHub no longer accepts your account password for `git push` over HTTPS. On Windows, Git for Windows includes Git Credential Manager, which opens the browser to sign in the first time; GitHub Desktop and the GitHub CLI (`gh auth login`) also work. `git init -b` and `git switch` need a recent Git (2.28 or later); with older versions use `git init` and `git checkout -b`.

## Versions of your code: tags, releases and going back

Semantic versioning, **MAJOR.MINOR.PATCH** — for example `v1.2.3`:

| Part | When it changes | Example |
| --- | --- | --- |
| MAJOR | Changes that alter the results | a new sample, a new model |
| MINOR | Additions that keep the results | a new robustness table |
| PATCH | Fixes | a typo in a table, a broken file path |

A typical history: `v0.9.0` conference draft → `v1.0.0` submitted → `v1.1.0` R&R, robustness added → `v1.1.1` typo in Table 4 → `v2.0.0` referee 2, new sample.

| Command | What it does |
| --- | --- |
| `git tag -a v1.0.0 -m "Submitted"` | name this version |
| `git push --tags` | send the tags to GitHub |
| `git diff v1.0.0 v1.1.0` | what changed between versions? |
| `git switch --detach v1.0.0` | look at the old version |
| `git restore <file>` | undo changes not yet committed |

## Versions of the software: same code, different answer

R 3.6.0 changed the default algorithm of `sample()`. The same seed gives a different draw (section 9 of the script):

```r
RNGkind(sample.kind = "Rounding");  set.seed(2019); sample(1:10, 1)   # R <= 3.5: 8
RNGkind(sample.kind = "Rejection"); set.seed(2019); sample(1:10, 1)   # R >= 3.6: 9
# To reproduce old results: RNGversion("3.5.0")
```

```text
[1] 8
[1] 9
```

Any bootstrap or subsample drawn before that change no longer reproduces without `RNGversion("3.5.0")`. Defaults, algorithms and packages change between versions, so record them:

- **R:** `renv` gives each project its own package library.

  ```r
  renv::init()       # a package library for this project
  renv::snapshot()   # writes the versions to renv.lock (commit it to Git)
  renv::restore()    # rebuilds the environment on another computer
  ```

- **Stata:** `version 18` (or yours) at the top of every do-file, and keep the user-written ado files (`reghdfe`, `ivreg2`…) inside the project folder.
- **Everyone:** write the software, versions and operating system in the README — `sessionInfo()` in R, `about` in Stata.

---

[← Presenting results](04-presenting-results.md) · [Contents](README.md) · [Next: Take-home messages and a task for your thesis →](06-take-home-and-thesis-task.md)
