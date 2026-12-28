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

### oci::registryPull

Default pull extracts the layer and returns manifest metadata.

Pull by digest can keep the layer archive.

Pull can extract layers into separate directories.

Multiple layers are applied in order or extracted separately.

❯ `oci::registryPull team/image:test`

Exited with code: `1`

**Error output**:

```text
FAIL     Layer digest mismatch, expected ⌜sha256:2cf24dba5fb0a30e26e83b2ac5b9e29e1b161e5c1fa7425e73043362938b9824⌝ got ⌜sha256:11d510e067d2cdcd7559bd86d27a2f4c20babd43670346b97af99b522c1f0075⌝.
```

❯ `oci::registryPull team/image:test`

Exited with code: `1`

**Error output**:

```text
FAIL     Invalid layer size ⌜bad⌝.
```

❯ `oci::registryPull team/image:test`

Exited with code: `1`

**Error output**:

```text
FAIL     Unsupported image, no layers found.
```

❯ `oci::registryPull team/image@sha256:aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa`

Exited with code: `1`

**Error output**:

```text
FAIL     Manifest digest mismatch expected ⌜sha256:aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa⌝ got ⌜sha256:bc5857ac9458293d5111ab85c952172cd7f56bceb4e3014ddc4cafac8927b313⌝.
```

❯ `oci::registryPull team/image:test`

Exited with code: `1`

**Error output**:

```text
FAIL     Unsupported registry authentication challenge.
```

❯ `oci::registryPull team/image:test`

Exited with code: `1`

**Error output**:

```text
FAIL     Registry token response is invalid.
```

