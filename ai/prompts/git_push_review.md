# Git Push Review

Find the following issues:

- typos
- errors
- factual mistakes
- code bugs
- syntax issues
- README mistakes
- markdown issues
- inconsistencies
- formatting errors
- security of any changes I made
- find anything I shouldn't have committed, including leaked tokens or API keys or anything else that shouldn't be committed to Git

Review the changes that will be pushed from the following Git checkout directory before I push it to the upstream git remote:

<ENV_PWD>

Run the following command in the directory above to capture the outgoing diff.
Review each change and its surrounding context against the instructions above.

```shell
git diff FETCH_HEAD..HEAD
```

Assume I have already git pulled from the intended upstream branch.
Use `FETCH_HEAD` as the comparison base without repeating this prerequisite.

Do not mention any uncommitted or untracked files in the checkout.

Do not list the changes and do not mention when no issues are found for each change.

I want absolutely minimal output showing only actual actionable issues.

I do NOT want an AI agent to fetch or modify my repository state in any way at this time.

Include file paths and line numbers so I can reference or approve fixes.

Note for Humans only: Use this alongside my
[git_review_push.sh](https://github.com/HariSekhon/DevOps-Bash-tools/blob/master/git/git_review_push.sh)
script which also shows the outgoing changes as well as generating some interesting stats.
