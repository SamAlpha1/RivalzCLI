# RivalzCLI

A small Ubuntu helper for checking, installing and launching the public `rivalz-node-cli` package.

## Commands
```bash
chmod +x rivalzctl.sh
./rivalzctl.sh check
./rivalzctl.sh install
./rivalzctl.sh update
./rivalzctl.sh run
```

`check` is read-only. `install` and `update` install the npm package globally and may require sudo. The helper requires Node.js 20 or newer and returns a failure if npm installation fails; it never reports a successful install after a failed command.

Run the mocked shell safety tests with `bash tests/test_rivalzctl.sh`.

Wallet and node configuration are entered directly into the Rivalz CLI when it runs; this repository does not store them.

---

## More from SamAlpha1

Before running unfamiliar GitHub or Web3 code, scan the account and its public repositories with **[GitHub Trust Auditor](https://samalpha1.github.io/GitHubTrustAuditor/)**.

Maintained by **[SamAlpha1](https://github.com/SamAlpha1)** · Follow **[@samalpha_ on X](https://x.com/samalpha_)**
