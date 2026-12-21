# AI Prompts

Template AI Prompts used by adjacent AI scripts.

The `ai_prompt_template.sh` script uses simple substitution of tags like:

```text
<FILENAMES>
```

or

```text
<ENV_NAME>
```

`<ENV_NAME>` is replaced with the value of the exported environment variable `NAME`.

Encountering a token for which no matching environment variable is set causes an error.

For example `<ENV_PWD>` will be replaced with the contents of `$PWD`.

The script prints the resulting prompt text and also copies it into your clipboard for pasting
into your favourite AI Agent and Model
(see the [HariSekhon/Knowledge-Base AI page](https://github.com/HariSekhon/Knowledge-Base/blob/main/ai.md)
for extensive notes on different models and agents).
