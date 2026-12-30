# Test suite lib-oci

## Test script 00.oci

### oci::registryLogin

❯ `oci::registryLogin docker.io`

Returned variables:

```text
REPLY='dockerhub'
```

❯ `oci::registryLogin ghcr.io`

Returned variables:

```text
REPLY='github'
```

❯ `oci::registryLogin https://GHCR.IO/`

Returned variables:

```text
REPLY='github'
```

❯ `oci::registryLogin registry.gitlab.com`

Returned variables:

```text
REPLY='gitlab'
```

❯ `oci::registryLogin 123456789012.dkr.ecr.us-east-1.amazonaws.com`

Returned variables:

```text
REPLY='ecr'
```

❯ `oci::registryLogin us-docker.pkg.dev`

Returned variables:

```text
REPLY='gar'
```

❯ `oci::registryLogin sample.azurecr.io`

Returned variables:

```text
REPLY='acr'
```

❯ `oci::registryLogin custom.example.test`

Returned variables:

```text
REPLY='generic'
```

❯ `oci::registryLogin custom.example.test type=gitlab`

Returned variables:

```text
REPLY='gitlab'
```

❯ `oci::registryLogin http://invalid.example.test`

Exited with code: `1`

**Error output**:

```text
FAIL     Invalid HTTPS registry hostname.
```

❯ `oci::registryLogin custom.example.test type=unknown`

Exited with code: `1`

**Error output**:

```text
FAIL     Unsupported registry type ⌜unknown⌝.
```

### oci insecure connections

Insecure flag reaches every request and is cleared by a secure login.

### oci::registryPushDirectory

❯ `oci::registryPushDirectory /missing-directory team/image:test`

Exited with code: `1`

**Error output**:

```text
FAIL     Directory does not exist.
```

github: pushed and pulled successfully.

ecr: pushed and pulled successfully.

acr: pushed and pulled successfully.

❯ `oci::registryPushDirectory "${input}" team/image:bad/tag`

Exited with code: `1`

**Error output**:

```text
FAIL     Invalid image tag 'bad/tag'.
```

### oci layer compression

❯ `oci::registryPushDirectory "${input}" team/image:test compression=invalid`

Exited with code: `1`

**Error output**:

```text
FAIL     Unsupported layer compression ⌜invalid⌝.
```

Gzip layers can be pushed, extracted, isolated, or kept as archives.

### oci::registryPullDirectory

Default pull extracts the layer and returns manifest metadata.

Pull by digest can keep the layer archive.

Pull can extract layers into separate directories.

Multiple layers are applied in order or extracted separately.

A missing image is reported after a bearer challenge.

❯ `oci::registryPullDirectory team/image:missing`

Exited with code: `1`

**Error output**:

```text
FAIL     Image not found ⌜team/image:missing⌝.
```

A missing image is reported with basic authentication.

❯ `oci::registryPullDirectory team/image:missing`

Exited with code: `1`

**Error output**:

```text
FAIL     Image not found ⌜team/image:missing⌝.
```

❯ `oci::registryPullDirectory team/image:test`

Exited with code: `1`

**Error output**:

```text
FAIL     Registry request failed after authentication (HTTP 500).
```

❯ `oci::registryPullDirectory team/image:test`

Exited with code: `1`

**Error output**:

```text
FAIL     Layer digest mismatch, expected ⌜sha256:2cf24dba5fb0a30e26e83b2ac5b9e29e1b161e5c1fa7425e73043362938b9824⌝ got ⌜sha256:11d510e067d2cdcd7559bd86d27a2f4c20babd43670346b97af99b522c1f0075⌝.
```

❯ `oci::registryPullDirectory team/image:test`

Exited with code: `1`

**Error output**:

```text
FAIL     Invalid layer size ⌜bad⌝.
```

❯ `oci::registryPullDirectory team/image:test`

Exited with code: `1`

**Error output**:

```text
FAIL     Unsupported image, no layers found.
```

❯ `oci::registryPullDirectory team/image@sha256:aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa`

Exited with code: `1`

**Error output**:

```text
FAIL     Manifest digest mismatch expected ⌜sha256:aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa⌝ got ⌜sha256:0bda03e846ae945e22842a3abe31235ef4bd4097d4658092886d4c06120e5bed⌝.
```

❯ `oci::registryPullDirectory team/image:test`

Exited with code: `1`

**Error output**:

```text
FAIL     Unsupported registry authentication challenge.
```

❯ `oci::registryPullDirectory team/image:test`

Exited with code: `1`

**Error output**:

```text
FAIL     Registry token response is invalid.
```

### oci::fetchManifest

Fetch returns the image manifest after a push.

❯ `oci::fetchManifest team/image:test`

Returned variables:

```text
REPLY_CODE='0'
REPLY_MAP=(
['manifests[0].digest']='sha256:aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa'
['manifests[0].mediaType']='application/vnd.oci.image.manifest.v1+json'
['manifests[0].platform.architecture']='amd64'
['manifests[0].platform.os']='linux'
['schemaVersion']='2'
)
REPLY_MAP2=(
['manifests.length']='1'
['schemaVersion']='!!int'
)
```

❯ `oci::fetchManifest team/image:missing`

Returned variables:

```text
REPLY_CODE='1'
```

❯ `oci::fetchManifest team/image:missing`

Returned variables:

```text
REPLY_CODE='1'
```

A successful fetch restores the manifest after a missing image.

❯ `oci::fetchManifest team/image:test`

Exited with code: `1`

**Error output**:

```text
FAIL     Registry request failed (HTTP 500).
```

An anonymous login can fetch a manifest.

