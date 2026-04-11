SoC Linux kernel maintainers group's tools for their workflow

## Example workflow

    git checkout soc/dt
    soc-tools/pw-review-soc.sh

    ...

    git fetch PULL_URL
    git checkout -b FOO/dt32 FETCH_HEAD
    git checkout -b FOO/dt64 FETCH_HEAD
    git checkout -b FOO/drivers FETCH_HEAD

    next-analysis/hist-pre-merge.sh origin/master..FETCH_HEAD

    git checkout soc/dt
    git rebase origin/soc/dt
    git pull --log --signoff PULL_URL

    ... do some testing ...

    git checkout for-next
    git merge soc/dt
    soc-tools/document-merges.sh
    vi arch/arm/arm-soc-for-next-contents.txt
    git add -p arch/arm/arm-soc-for-next-contents.txt && git commit --signoff -m "soc: document merges"
    git push origin for-next soc/dt

## Installation

1. Go to the "soc" Linux kernel repository.
2. path/soc-tools/install.sh

## Uninstallation

1. Go to the "soc" Linux kernel repository.
2. rm -f .git/hooks/post-commit .git/hooks/post-applypatch .git/hooks/post-merge

next-analysis from: https://github.com/krzk/next-analysis
