# Git Push Review

Find the following issues:

- typos
- errors
- factual mistakes
- code bugs
- syntax issues
- security issues
- README mistakes
- markdown issues
- inconsistencies
- formatting errors

in the what will be git pushed in following Git checkout directory:

<ENV_PWD>

Before I push it to the upstream git remote.

Use this git diff command below in the given directory above to get the changes that will be git pushed out
to capture the entire diff of outgoing changes that will be pushed upstream and evaluate it and
its surrounding git diff context lines against the above instructions:

```shell
git diff FETCH_HEAD..HEAD
```

Ensure use of line numbers so I can easily reference or approve fixes.

This is useful to be used in combination with my
[git_review_push.sh](https://github.com/HariSekhon/DevOps-Bash-tools/blob/master/git/git_review_push.sh)
which shows the outgoing changes and also generates some interesting stats too.
