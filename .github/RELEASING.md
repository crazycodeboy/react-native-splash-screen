# Publishing a stable release

The [npm package check](workflows/npm-package.yml) runs without publishing rights on pull requests and on pushes to `master`. Its summary contains the commit, version and SHA-512 integrity string of the tarball. Use the result from the merged commit. Check the native tests and review the archive and release notes before approving a version.

## One-time configuration

1. Limit the GitHub environment `npm-publish` to the branch `master`. The release workflow uses GitHub-hosted runners.
2. In the [npm package settings](https://www.npmjs.com/package/react-native-splash-screen/access), add GitHub Actions as a [trusted publisher](https://docs.npmjs.com/trusted-publishers/). Use owner `crazycodeboy`, repository `react-native-splash-screen`, filename `publish-npm.yml` and environment `npm-publish`. Allow direct `npm publish`. The workflow needs no npm token or separate dist-tag permission.
3. Confirm the configuration from npm. Configuring trust requires the maintainer's two-factor authentication.

## Release

The package check compares the complete file list with `releaseFiles` in [npm-release.mjs](scripts/npm-release.mjs). It installs the archive offline and compares the installed bytes with the checkout. Keep the Android XML and iOS XIB in the package. Verify that both React Native templates report the same archive digest and that their simulator tests pass. When intentionally changing the package contents, review the allowlist and the tests together.

1. After maintainer approval, tag the reviewed `master` commit as `vX.Y.Z` and push the tag. Pushing a tag does not publish a package.
2. As the repository owner, run [Publish to npm](workflows/publish-npm.yml) on `master`. Enter `X.Y.Z` and the full `sha512-…` string from the approved package check. If the branch has moved, review the new commit before proceeding. Never move a published tag.
3. The workflow verifies the tag, package, version, archive digest and current npm version. It publishes the same archive with provenance via OIDC. A separate job checks the public `latest` version, downloads the tarball and tests installation with scripts disabled and peer dependencies omitted.
4. Confirm the public package and the verification result before publishing GitHub release notes. Include upgrade instructions, evidence of the fix and any untested platforms.

If the publish job succeeds but verification fails, check the public version, integrity and tarball first. npm can serve a cached 404 for the archive after `latest` changes. Verification waits for up to eight minutes for metadata and file availability.

Use [Verify public npm package](workflows/verify-npm.yml) on `master` to recheck a release without an upload. Enter the released version and its reviewed SHA-512 from the original master package check. The release workflow restricts publishing to the first attempt, so GitHub may skip its dependent verification job on a rerun. Investigate any digest mismatch before proceeding. Never dispatch another publish for a version already on npm.

Pull requests that change the verifier also test downloading and installing the current public version. These smoke tests read their expected digest from npm. For a release decision, always use the independently reviewed digest.

For a version already submitted through [staged publishing](https://docs.npmjs.com/staged-publishing/), finish the existing approval in npm instead of dispatching this workflow.
