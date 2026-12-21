# AI Prompts

Template AI Prompts used by adajacent AI scripts.

The `ai_prompt_temoplate.sh` script uses simple substitution of tags like:

```text
<FILENAMES>
```

or

```text
<ENV_PWD>
```

In this latter case, any environment variable matching after the ENV_ will be inferred as a replacement
eg. the contents of `$PWD`.

The script both prints and immediately copies resulting prompt text into your clipboard to be pasted
in to your favourite AI Agent and Model
(see the [HariSekhon/Knowledge-Base AI page](https://github.com/HariSekhon/Knowledge-Base/blob/main/ai.md)
for extensive notes on different models and agents).
