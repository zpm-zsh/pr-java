# Plugin for ZSH who display Java info

Plugin creates a global variable `pr_java` with the Java version that can be displayed in prompts. It is shown only inside a project with `pom.xml`, `build.gradle` or `build.gradle.kts` in the current or a parent directory. The version is parsed from the first line of `java -version` and cached per directory and java binary.

### Example

```sh
PROMPT='$pr_java ...REST OF PROMPT'
```

## Settings

Set these before the prompt is drawn; they are read on every prompt.

| Variable | Default | Description |
|---|---|---|
| `PR_JAVA_SYMBOL` | `󰬷` (U+F0B37, nf-md-language_java) | Symbol before the Java version |

## Installation

### This plugin depends on [zsh-helpers](https://github.com/zpm-zsh/helpers) and [zsh-colors](https://github.com/zpm-zsh/colors)

If you don't use [zpm](https://github.com/zpm-zsh/zpm), install them manually and activate them before this plugin.

### If you use my [ZPM](https://github.com/zpm-zsh/zpm)

* Add `zpm load zpm-zsh/pr-java` into your `.zshrc`
