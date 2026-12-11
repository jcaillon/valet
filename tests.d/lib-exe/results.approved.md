# Test suite lib-exe

## Test script 00.lib-exe

For these tests, we will use a special command `fake` defined as such:

❯ `declare -f fake`

**Standard output**:

```text
fake () 
{ 
    local inputStreamContent;
    if [[ $* == *"--std-in"* ]]; then
        bash::readStdIn;
        inputStreamContent="${REPLY}";
    fi;
    local IFS=" ";
    echo "🙈 mocking fake $*";
    if [[ -n ${inputStreamContent:-} ]]; then
        echo "Input stream: <${inputStreamContent}>";
    fi;
    echo "INFO: log line from fake mock to stderr" 1>&2;
    if [[ $* == *"--error"* ]]; then
        echo "ERROR: returning error from fake" 1>&2;
        return 1;
    fi;
    if [[ ${1:-} == "--retry" ]]; then
        if ((RETRY_COUNT < ${2})); then
            RETRY_COUNT=$((RETRY_COUNT + 1));
            echo "ERROR: retrying fake command, attempt ${RETRY_COUNT}" 1>&2;
            return 1;
        fi;
    fi
}
```

### ✅ Testing exe::invoke

Normal invocation:

❯ `exe::invoke fake`

Returned variables:

```text
REPLY_CODE='0'
REPLY='🙈 mocking fake 
'
REPLY2='INFO: log line from fake mock to stderr
'
```

Error, fails (exit):

❯ `exe::invoke fake --error`

Exited with code: `1`

**Error output**:

```text
TRACE    Fake standard output stream:
/tmp/valet.valet.d/saved-files/1987-05-25T01-00-00+0000--PID_001234--fake-stdout
   1 ░ 🙈 mocking fake --error
TRACE    Fake standard error stream:
/tmp/valet.valet.d/saved-files/1987-05-25T01-00-00+0000--PID_001234--fake-stderr
   1 ░ INFO: log line from fake mock to stderr
   2 ░ ERROR: returning error from fake
FAIL     The command fake ended with exit code 1 in 1.000s.
```

Error, fails with message (exit):

❯ `exe::invoke fake --error --- failMessage=Custom\ error\ message.`

Exited with code: `1`

**Error output**:

```text
TRACE    Fake standard output stream:
/tmp/valet.valet.d/saved-files/1987-05-25T01-00-00+0000--PID_001234--fake-stdout
   1 ░ 🙈 mocking fake --error
TRACE    Fake standard error stream:
/tmp/valet.valet.d/saved-files/1987-05-25T01-00-00+0000--PID_001234--fake-stderr
   1 ░ INFO: log line from fake mock to stderr
   2 ░ ERROR: returning error from fake
FAIL     The command fake ended with exit code 1 in 1.000s.
Custom error message.
```

Error but with no fail option:

❯ `exe::invoke fake --error --- noFail=true`

Returned variables:

```text
REPLY_CODE='1'
REPLY='🙈 mocking fake --error
'
REPLY2='INFO: log line from fake mock to stderr
ERROR: returning error from fake
'
```

Input stream from string:

❯ `exe::invoke fake --std-in --- noFail=true stdin=input_stream`

Returned variables:

```text
REPLY_CODE='0'
REPLY='🙈 mocking fake --std-in
Input stream: <input_stream
>
'
REPLY2='INFO: log line from fake mock to stderr
'
```

Input stream from string with trace mode:

❯ `exe::invoke fake --std-in --- noFail=true stdin=input_stream`

**Error output**:

```text
TRACE    Executing the command fake with arguments: 
--std-in
TRACE    The command will be executed as:
"fake" "${@}" <<<'input_stream' 1>"/tmp/valet-stdout.f" 2>"/tmp/valet-stderr.f"
TRACE    Options: noFail=true, warnOnFailure=false, acceptableCodes=0, replyPathOnly=false
TRACE    Fake standard input from string:
/tmp/valet.valet.d/saved-files/1987-05-25T01-00-00+0000--PID_001234--fake-stdin
TRACE    Fake standard output stream:
/tmp/valet.valet.d/saved-files/1987-05-25T01-00-00+0000--PID_001234--fake-stdout
   1 ░ 🙈 mocking fake --std-in
   2 ░ Input stream: <input_stream
   3 ░ >
TRACE    Fake standard error stream:
/tmp/valet.valet.d/saved-files/1987-05-25T01-00-00+0000--PID_001234--fake-stderr
   1 ░ INFO: log line from fake mock to stderr
DEBUG    The command fake ended with exit code 0 in 1.000s.
```

Returned variables:

```text
REPLY_CODE='0'
REPLY='🙈 mocking fake --std-in
Input stream: <input_stream
>
'
REPLY2='INFO: log line from fake mock to stderr
'
```

Input stream for file:

❯ `exe::invoke fake --std-in --- stdinFile=/tmp/valet-temp`

Returned variables:

```text
REPLY_CODE='0'
REPLY='🙈 mocking fake --std-in
Input stream: <Input stream content from a file>
'
REPLY2='INFO: log line from fake mock to stderr
'
```

Make error 1 acceptable:

❯ `exe::invoke fake --error --- acceptableCodes=1`

Returned variables:

```text
REPLY_CODE='0'
REPLY='🙈 mocking fake --error
'
REPLY2='INFO: log line from fake mock to stderr
ERROR: returning error from fake
'
```

Do not redirect the output:

❯ `exe::invoke fake --- noRedirection=true`

**Standard output**:

```text
🙈 mocking fake 
```

**Error output**:

```text
INFO: log line from fake mock to stderr
```

Returned variables:

```text
REPLY_CODE='0'
REPLY=''
REPLY2=''
```

Return the paths instead of content:

❯ `exe::invoke fake --- replyPathOnly=true`

Returned variables:

```text
REPLY_CODE='0'
REPLY='/tmp/valet-stdout.f'
REPLY2='/tmp/valet-stderr.f'
```

Use custom files:

❯ `exe::invoke fake --- replyPathOnly=true stderrPath=/tmp/valet.d/f1-2 stdoutPath=/tmp/valet-temp`

Returned variables:

```text
REPLY_CODE='0'
REPLY='/tmp/valet-temp'
REPLY2='/tmp/valet.d/f1-2'
```

> cat `/tmp/valet-temp`

```text
🙈 mocking fake 

```

Append output:

❯ `exe::invoke fake --- appendRedirect=true stdoutPath=/tmp/valet-temp`

Returned variables:

```text
REPLY_CODE='0'
REPLY='test
🙈 mocking fake 
'
REPLY2='INFO: log line from fake mock to stderr
'
```

Append output:

❯ `exe::invoke fake --- appendRedirect=true stderrPath=/tmp/valet-temp`

Returned variables:

```text
REPLY_CODE='0'
REPLY='🙈 mocking fake 
'
REPLY2='test
INFO: log line from fake mock to stderr
'
```

Group redirects:

❯ `exe::invoke fake --- groupRedirect=true stdoutPath=/tmp/valet-temp`

Returned variables:

```text
REPLY_CODE='0'
REPLY='🙈 mocking fake 
INFO: log line from fake mock to stderr
'
REPLY2='🙈 mocking fake 
INFO: log line from fake mock to stderr
'
```

Only warn on errors:

❯ `exe::invoke fake --error --- warnOnFailure=true`

**Error output**:

```text
TRACE    Fake standard output stream:
/tmp/valet.valet.d/saved-files/1987-05-25T01-00-00+0000--PID_001234--fake-stdout
   1 ░ 🙈 mocking fake --error
TRACE    Fake standard error stream:
/tmp/valet.valet.d/saved-files/1987-05-25T01-00-00+0000--PID_001234--fake-stderr
   1 ░ INFO: log line from fake mock to stderr
   2 ░ ERROR: returning error from fake
WARNING  The command fake ended with exit code 1 in 1.000s.
```

Returned variables:

```text
REPLY_CODE='1'
REPLY='🙈 mocking fake --error
'
REPLY2='INFO: log line from fake mock to stderr
ERROR: returning error from fake
'
```

Starting with command:

❯ `exe::invoke command fake-command --std-in --- noFail=true stdin=input_stream failMessage=custom\ message`

**Error output**:

```text
TRACE    Executing the command fake-command with arguments: 
fake-command --std-in
TRACE    The command will be executed as:
"command" "${@}" <<<'input_stream' 1>"/tmp/valet-stdout.f" 2>"/tmp/valet-stderr.f"
TRACE    Options: noFail=true, warnOnFailure=false, acceptableCodes=0, replyPathOnly=false
TRACE    Fake-command standard input from string:
/tmp/valet.valet.d/saved-files/1987-05-25T01-00-00+0000--PID_001234--fake-command-stdin
TRACE    Fake-command standard output stream:
/tmp/valet.valet.d/saved-files/1987-05-25T01-00-00+0000--PID_001234--fake-command-stdout
   1 ░ ok
TRACE    Fake-command had no standard error stream.
DEBUG    The command fake-command ended with exit code 0 in 1.000s.
```

Returned variables:

```text
REPLY_CODE='0'
REPLY='ok
'
REPLY2=''
```

Auto clean CR on windows.

Keep CR on windows.

retry 3 times, succeed the fourth time

❯ `test::func exe::invoke fake --retry 3 --- retryCount=3`

❯ `exe::invoke fake --retry 3 --- retryCount=3`

**Error output**:

```text
TRACE    The command fake ended with exit code 1 in 1.000s.
Retrying command fake (attempt 1/3) after failure with exit code 1.
TRACE    The command fake ended with exit code 1 in 1.000s.
Retrying command fake (attempt 2/3) after failure with exit code 1.
TRACE    The command fake ended with exit code 1 in 1.000s.
Retrying command fake (attempt 3/3) after failure with exit code 1.
```

Returned variables:

```text
REPLY_CODE='0'
REPLY='🙈 mocking fake --retry 3
'
REPLY2='INFO: log line from fake mock to stderr
'
```

retry 6 times with log at debug level, succeed at the end

❯ `test::func exe::invoke fake --retry 6 --- retryCount=6 retryBaseDelayMilliseconds=100 retryMaxDelayMilliseconds=1000`

❯ `exe::invoke fake --retry 6 --- retryCount=6 retryBaseDelayMilliseconds=100 retryMaxDelayMilliseconds=1000`

**Error output**:

```text
DEBUG    Executing the command fake.
TRACE    Fake standard output stream:
   1 ░ 🙈 mocking fake --retry 6
TRACE    Fake standard error stream:
   1 ░ INFO: log line from fake mock to stderr
   2 ░ ERROR: retrying fake command, attempt 1
TRACE    The command fake ended with exit code 1 in 1.000s.
Retrying command fake (attempt 1/6) after failure with exit code 1.
DEBUG    🙈 mocking sleep with arguments: 0.100
TRACE    Fake standard output stream:
   1 ░ 🙈 mocking fake --retry 6
TRACE    Fake standard error stream:
   1 ░ INFO: log line from fake mock to stderr
   2 ░ ERROR: retrying fake command, attempt 2
TRACE    The command fake ended with exit code 1 in 1.000s.
Retrying command fake (attempt 2/6) after failure with exit code 1.
DEBUG    🙈 mocking sleep with arguments: 0.200
TRACE    Fake standard output stream:
   1 ░ 🙈 mocking fake --retry 6
TRACE    Fake standard error stream:
   1 ░ INFO: log line from fake mock to stderr
   2 ░ ERROR: retrying fake command, attempt 3
TRACE    The command fake ended with exit code 1 in 1.000s.
Retrying command fake (attempt 3/6) after failure with exit code 1.
DEBUG    🙈 mocking sleep with arguments: 0.400
TRACE    Fake standard output stream:
   1 ░ 🙈 mocking fake --retry 6
TRACE    Fake standard error stream:
   1 ░ INFO: log line from fake mock to stderr
   2 ░ ERROR: retrying fake command, attempt 4
TRACE    The command fake ended with exit code 1 in 1.000s.
Retrying command fake (attempt 4/6) after failure with exit code 1.
DEBUG    🙈 mocking sleep with arguments: 0.800
TRACE    Fake standard output stream:
   1 ░ 🙈 mocking fake --retry 6
TRACE    Fake standard error stream:
   1 ░ INFO: log line from fake mock to stderr
   2 ░ ERROR: retrying fake command, attempt 5
TRACE    The command fake ended with exit code 1 in 1.000s.
Retrying command fake (attempt 5/6) after failure with exit code 1.
DEBUG    🙈 mocking sleep with arguments: 1.000
TRACE    Fake standard output stream:
   1 ░ 🙈 mocking fake --retry 6
TRACE    Fake standard error stream:
   1 ░ INFO: log line from fake mock to stderr
   2 ░ ERROR: retrying fake command, attempt 6
TRACE    The command fake ended with exit code 1 in 1.000s.
Retrying command fake (attempt 6/6) after failure with exit code 1.
DEBUG    🙈 mocking sleep with arguments: 1.000
DEBUG    The command fake ended with exit code 0 in 1.000s.
```

Returned variables:

```text
REPLY_CODE='0'
REPLY='🙈 mocking fake --retry 6
'
REPLY2='INFO: log line from fake mock to stderr
'
```

retry 1 times with log at trace level, succeed at the end

❯ `test::func exe::invoke fake --retry 1 --- retryCount=1`

❯ `exe::invoke fake --retry 1 --- retryCount=1`

**Error output**:

```text
TRACE    Executing the command fake with arguments: 
--retry 1
TRACE    The command will be executed as:
"fake" "${@}" 1>"/tmp/valet-stdout.f" 2>"/tmp/valet-stderr.f"
TRACE    Options: noFail=false, warnOnFailure=false, acceptableCodes=0, replyPathOnly=false
TRACE    No standard input.
TRACE    Fake standard output stream:
   1 ░ 🙈 mocking fake --retry 1
TRACE    Fake standard error stream:
   1 ░ INFO: log line from fake mock to stderr
   2 ░ ERROR: retrying fake command, attempt 1
TRACE    Fake standard output stream:
/tmp/valet.valet.d/saved-files/1987-05-25T01-00-00+0000--PID_001234--fake-try0-stdout
TRACE    Fake error output stream:
/tmp/valet.valet.d/saved-files/1987-05-25T01-00-00+0000--PID_001234--fake-try0-stderr
TRACE    The command fake ended with exit code 1 in 1.000s.
Retrying command fake (attempt 1/1) after failure with exit code 1.
DEBUG    🙈 mocking sleep with arguments: 0.500
TRACE    Fake standard output stream:
/tmp/valet.valet.d/saved-files/1987-05-25T01-00-00+0000--PID_001234--fake-stdout
   1 ░ 🙈 mocking fake --retry 1
TRACE    Fake standard error stream:
/tmp/valet.valet.d/saved-files/1987-05-25T01-00-00+0000--PID_001234--fake-stderr
   1 ░ INFO: log line from fake mock to stderr
DEBUG    The command fake ended with exit code 0 in 1.000s.
```

Returned variables:

```text
REPLY_CODE='0'
REPLY='🙈 mocking fake --retry 1
'
REPLY2='INFO: log line from fake mock to stderr
'
```

