# Git Push Review

Find the following issues:

- typos
- errors
- factual mistakes
- code bugs
- syntax issues
- security of any changes I made
- find anything I shouldn't have committed, including leaked tokens or api keys or anything else that shouldn't be committed to Git
- README mistakes
- markdown issues
- inconsistencies
- formatting errors

Review the changes that will be pushed from the following Git checkout directory:

<ENV_PWD>

Before I push it to the upstream git remote.

Run the following command in the directory above to capture the outgoing diff.
Review each change and its surrounding context against the instructions above.

```shell
git diff FETCH_HEAD..HEAD
```

I am aware that this depends on me having done a `git pull` first and that the `FETCH_HEAD` is
the remote I am going to push to so you don't need to waste my attention by mentioning that.

Do not mention any uncommitted or untracked files in the checkout.

I do NOT want an AI agent to fetch or modify my repository state in any way at this time.

Include file paths and line numbers so I can reference or approve fixes.

Note for Humans only: this is useful to be used in combination with my
[git_review_push.sh](https://github.com/HariSekhon/DevOps-Bash-tools/blob/master/git/git_review_push.sh)
which shows the outgoing changes and also generates some interesting stats too.
