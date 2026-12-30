---
title: oci
cascade:
  type: docs
url: /docs/libraries/oci
---

## oci::fetchManifest

Fetch the manifest of an image from the OCI registry.

Inputs:

- `$1`: **image** _as string_:

  The OCI image to pull from the registry (repository:tag, without the registry domain).

Returns:

- `${REPLY_CODE}`:
  - 0 if the image manifest was successfully fetched
  - 1 if the image manifest was missing (image not found)
- `${REPLY_MAP}`: an associative array representing the image manifest with each value of the JSON accessible in flattened nested dot notation.
- `${REPLY_MAP2}`: an associative array representing the image manifest, containing the metadata of each node: tags (YAML type) of each non string values and length of arrays.

Example usage:

```bash
oci::fetchManifest "my-registry/my-image:tag"
echo "${REPLY}"
```

## oci::registryLogin

Login to the given OCI registry using the provided credentials.

Credentials are kept in shell variables and may be exposed by trace logging.

ECR expects the username "AWS" and an ECR login password. Google Artifact Registry
accepts the username "oauth2accesstoken" and a Google access token. Azure accepts
registry credentials or an ACR refresh token with the all-zero GUID username
"00000000-0000-0000-0000-000000000000".

Inputs:

- `$1`: **registry** _as string_:

  The URL of the OCI registry to log in to.

- `${username}` _as string_:

  The username for the OCI registry.

- `${password}` _as string_:

  The password for the OCI registry.

- `${type}` _as string_:

  The type of the OCI registry (dockerhub, github, gitlab, ecr, gar, acr, or generic).

  (defaults to detection from the hostname, falling back to generic).

- `${insecure}` _as bool_:

  Whether to disable TLS certificate verification for registry and authentication requests.

  (defaults to false).

Returns:

- `${REPLY}`: The registry type determined or used for the login.

Example usage:

```bash
oci::registryLogin "ghcr.io" username="user" password="token"
```

## oci::registryPullDirectory

Pull an image from the OCI registry.

Will list all the layers of the image and download them to the specified path.
This function only works for image manifests, not for OCI image indexes (manifest of manifests).

The resulting associative arrays will contain representations of the "layers" json array of the image manifest
as returned by the json::parseFile function:

```sh
REPLY_MAP['layers[0].mediaType']="application/vnd.oci.image.layer.v1.tar"
REPLY_MAP['layers[0].digest']="sha256:22af0898315a239117308d39acd80636326c4987510b0ec6848e58eb584ba82e"
REPLY_MAP['layers[0].size']="12345"
REPLY_MAP['layers[0].annotations.key']="value"
REPLY_MAP['layers[1].mediaType']="application/vnd.oci.image.layer.v1.tar"
REPLY_MAP['layers[1].digest']="sha256:xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"
REPLY_MAP['layers[1].size']="6"
REPLY_MAP['layers[1].annotations.key2']="value2"
```

Inputs:

- `$1`: **image** _as string_:

  The OCI image to pull from the registry (repository:tag, without the registry domain).

- `${path}` _as string_:

  The path where to save the downloaded layers of the image.

  (defaults to the current working directory)

- `${noUntar}` _as string_:

  Whether to skip untarring the downloaded layers, in which case the .tar files will be kept as-is
  and named according to their digest (without the leading "sha256:") (i.e. <digest>.tar).
  Gzip-compressed layers retain their compression and also use the .tar extension.

  (defaults to false)

- `${noOverride}` _as string_:

  If true, layers will be extracted in separated sud directories, named after the layer digest.
  By default, all layers will be extracted in the current directory and files may be overwritten if they have the same name.

  (defaults to false)

Returns:

- `${REPLY}`: The digest of the pulled image.
- `${REPLY_MAP}`: an associative array representing the image manifest with each value of the JSON accessible in flattened nested dot notation.
- `${REPLY_MAP2}`: an associative array representing the image manifest, containing the metadata of each node: tags (YAML type) of each non string values and length of arrays.

Example usage:

```bash
oci::registryPullDirectory "my-registry/my-image:tag" path="${HOME}/oci" noUntar=false noOverride=false
echo "${REPLY}"
```

## oci::registryPushDirectory

Push a local directory as a single layer to the OCI registry.
Symbolic links, hard links and special files are rejected.

Will create a single layer manifest from the specified directory and upload it to the OCI registry.
The manifest artifact type is application/vnd.jcaillon.valet.directory.v1.

Inputs:

- `$1`: **directory** _as string_:

  The local directory to push to the OCI registry.

- `$2`: **image** _as string_:

  The OCI image to push to (repository:tag, without the registry domain).

- `${annotations}` _as string_:

  Comma separated of key=value Annotations to attach to the pushed image manifest.

  (defaults to empty)

- `${compression}` _as string_:

  Compression algorithm to use for the layer tarball, supports tar and tar+gzip.

  (defaults to tar)

Returns:

- `${REPLY}`: The digest of the pushed image.

Example usage:

```bash
oci::registryPushDirectory "path/to/directory" "my-namespace/my-image:tag"
echo "${REPLY}"
```

> [!IMPORTANT]
> Documentation generated for the version 0.50.14 (2026-12-30).
