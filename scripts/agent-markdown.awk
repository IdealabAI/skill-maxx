# Validate the repository's portable AGENT.toml format and render Claude Markdown.
function invalid(message) {
    print FILENAME ":" FNR ": " message > "/dev/stderr"
    failed = 1
    exit 1
}
function decode(value,    result, i, ch) {
    result = ""
    for (i = 1; i <= length(value); i++) {
        ch = substr(value, i, 1)
        if (ch == "\\") {
            ch = substr(value, ++i, 1)
            if (ch != "\\" && ch != "\"") invalid("unsupported escape in " key)
        }
        result = result ch
    }
    return result
}
{
    sub(/\r$/, "")
    if ($0 ~ /[\001-\010\013-\037\177]/) invalid("unexpected control character")
    if (multiline) {
        if ($0 ~ /^[ \t]*"""[ \t]*(#.*)?$/) {
            values[key] = values[key] substr($0, 1, index($0, "\"\"\"") - 1)
            multiline = 0
        } else {
            if (index($0, "\"\"\"")) invalid("the closing triple quotes must occupy their own line")
            values[key] = values[key] decode($0) "\n"
        }
        next
    }
    if ($0 ~ /^[ \t]*(#.*)?$/) next
    if (!match($0, /^[ \t]*[A-Za-z0-9_-]+[ \t]*=[ \t]*/)) invalid("expected a field assignment")
    value = substr($0, RLENGTH + 1)
    key = substr($0, 1, RLENGTH)
    gsub(/[ \t=]/, "", key)
    if (key != "name" && key != "description" && key != "developer_instructions") invalid("unsupported field " key)
    if (key in seen) invalid("duplicate field " key)
    seen[key] = 1
    if (key == "developer_instructions" && value == "\"\"\"") {
        multiline = 1
        next
    }
    if (!match(value, /^"([^"\\]|\\.)*"/)) invalid("expected a double-quoted string for " key)
    tail = substr(value, RLENGTH + 1)
    if (tail !~ /^[ \t]*(#.*)?$/) invalid("unexpected text after " key)
    values[key] = decode(substr(value, 2, RLENGTH - 2))
}
END {
    if (failed) exit 1
    if (multiline) invalid("unterminated developer_instructions string")
    count = split("name description developer_instructions", required, " ")
    for (i = 1; i <= count; i++) {
        key = required[i]
        if (values[key] !~ /[^ \t\n]/) invalid("missing or empty field " key)
    }
    if (values["name"] != skill) invalid("name must match the skill directory " skill)
    gsub(/'/, "''", values["description"])
    printf "---\nname: '%s'\ndescription: '%s'\n---\n\n%s", skill, values["description"], values["developer_instructions"]
    if (values["developer_instructions"] !~ /\n$/) printf "\n"
}
