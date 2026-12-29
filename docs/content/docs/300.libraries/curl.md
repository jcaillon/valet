---
title: curl
cascade:
  type: docs
url: /docs/libraries/curl
---

## curl::download

This function is a wrapper around curl to save a request result in a file.
It allows you to check the http status code and return 1 if it is not acceptable.
It invokes curl with the following options (do not repeat them): -sSL -w "%{response_code}" -o ${2}.

Inputs:

- `$1`: **url** _as string_:

  The url to download

- `$@`: **curl arguments** _as any_:

  options for curl

- `${output}` _as string_:

  (optional) the file in which to save the output of curl.
  Set to an empty string to create a temporary file instead.

  (defaults to "")

- `${noFail}` _as bool_:

  (optional) A boolean to indicate wether or not the function should call core::fail (exit)
  in case the execution fails. By default, if the execution fails, the script will exit.

  (defaults to false)

- `${acceptableCodes}` _as string_:

  (optional) list of http status codes that are acceptable, comma separated

  (defaults to 200,201,202,204,301,304,308)

- `${failMessage}` _as string_:

  (optional) The message to display on failure.

  (defaults to "")

Returns:

- `${REPLY_CODE}`:
  - 0 if curl succeeds and the http status code is acceptable
  - 1 otherwise
- `${REPLY}`: the path to the file where the content was saved
- `${REPLY2}`: the content of curl stderr
- `${REPLY3}`: the http status code

Example usage:

```bash
curl::download https://example.com --- output=/filePath
curl::download https://example2.com -H "header: value" --- noFail=true acceptableCodes=200,201 output=/filePath
echo "The curl command ended with exit code ⌜${REPLY_CODE}⌝, the http return code was ⌜${REPLY2}⌝: ${REPLY}"
```

## curl::request

This function is a wrapper around curl to save the content of a request in a variable.
It allows you to check the http status code and return 1 if it is not acceptable.
It invokes curl with the following options (do not repeat them): -sSL -w "%{response_code}" -o "tempfile".

Inputs:

- `$1`: **url** _as string_:

  The url to request

- `$@`: **curl arguments** _as any_:

  options for curl

- `${noFail}` _as bool_:

  (optional) A boolean to indicate wether or not the function should call core::fail (exit)
  in case the execution fails. By default, if the execution fails, the script will exit.

  (defaults to false)

- `${acceptableCodes}` _as string_:

  (optional) list of http status codes that are acceptable, comma separated

  (defaults to 200,201,202,204,301,304,308)

- `${failMessage}` _as string_:

  (optional) The message to display on failure.

  (defaults to "")

Returns:

- `${REPLY_CODE}`:
  - 0 if curl succeeds and the http status code is acceptable
  - 1 otherwise
- `${REPLY}`: the content of the request
- `${REPLY2}`: the content of curl stderr
- `${REPLY3}`: the http status code

Example usage:

```bash
curl::request https://example.com
curl::request https://example.com -X POST -H 'Authorization: token' --- noFail=true
echo "The curl command ended with exit code ⌜${REPLY_CODE}⌝, the http return code was ⌜${REPLY2}⌝: ${REPLY}"
```

> [!IMPORTANT]
> Documentation generated for the version 0.49.17 (2026-12-29).
