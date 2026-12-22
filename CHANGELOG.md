# Changelog

All notable changes to this project are documented here. The format follows [Conventional Commits](https://www.conventionalcommits.org) and versions follow [Semantic Versioning](https://semver.org). From 0.3.0 on, release-please writes this file.

## [0.55.0](https://github.com/ulrichlehner/agent-playbook/compare/v0.54.1...v0.55.0) (2026-12-22)


### Features

* **ui-design:** recommend fluid type in rem for websites ([#311](https://github.com/ulrichlehner/agent-playbook/issues/311)) ([78bf72d](https://github.com/ulrichlehner/agent-playbook/commit/78bf72de4849b3e19a4a4c17d430cb5f9c92597e))


### Bug Fixes

* **ui-design:** warn about a hover that restarts a running animation ([#309](https://github.com/ulrichlehner/agent-playbook/issues/309)) ([6fbcb3a](https://github.com/ulrichlehner/agent-playbook/commit/6fbcb3aa14ab7ae6df89c0cf8da89434361d2a39))

## [0.54.1](https://github.com/ulrichlehner/agent-playbook/compare/v0.54.0...v0.54.1) (2026-12-22)


### Bug Fixes

* **github-setup:** clear the release PR after a late approval ([#307](https://github.com/ulrichlehner/agent-playbook/issues/307)) ([294cda8](https://github.com/ulrichlehner/agent-playbook/commit/294cda818f32979d33e0fee3ba882435071946dd))

## [0.54.0](https://github.com/ulrichlehner/agent-playbook/compare/v0.53.0...v0.54.0) (2026-12-21)


### Features

* **ui-design:** pitfalls by part and a check for unset CSS variables ([#303](https://github.com/ulrichlehner/agent-playbook/issues/303)) ([68bff36](https://github.com/ulrichlehner/agent-playbook/commit/68bff369e33e83f03c4dba48014f081a2c907814))


### Bug Fixes

* **sandbox:** GitHub CLI 2.108.0 and Starship 1.28.1 security updates ([#305](https://github.com/ulrichlehner/agent-playbook/issues/305)) ([e9546aa](https://github.com/ulrichlehner/agent-playbook/commit/e9546aa25aac8bdaab64a0e1d43d805975cfe724))

## [0.53.0](https://github.com/ulrichlehner/agent-playbook/compare/v0.52.1...v0.53.0) (2026-12-21)


### Features

* **kit:** keep the host clean, as a core rule ([#300](https://github.com/ulrichlehner/agent-playbook/issues/300)) ([b9f396b](https://github.com/ulrichlehner/agent-playbook/commit/b9f396be8af80ccc31f3b850059d678b8a1c1c13))


### Bug Fixes

* **deps:** bump the sandbox-tools group in /kit/.agents/sandbox with 3 updates ([#299](https://github.com/ulrichlehner/agent-playbook/issues/299)) ([583ea9e](https://github.com/ulrichlehner/agent-playbook/commit/583ea9ec3928d85aa5c5d58f8222998ed7308bf5))

## [0.52.1](https://github.com/ulrichlehner/agent-playbook/compare/v0.52.0...v0.52.1) (2026-12-17)


### Bug Fixes

* **git-hygiene:** own worktree per agent, worktree-safe tidy ([#291](https://github.com/ulrichlehner/agent-playbook/issues/291)) ([0d6b220](https://github.com/ulrichlehner/agent-playbook/commit/0d6b2203a684d21eb738d4e4832eacbff4a2deff))
* **git-hygiene:** worktrees in dev containers, quiet tidy ([#294](https://github.com/ulrichlehner/agent-playbook/issues/294)) ([c585e07](https://github.com/ulrichlehner/agent-playbook/commit/c585e079db7b4cd91c44db84dc0c507fea02b099))
* **github-setup:** re-check release PR when its checks finish ([#295](https://github.com/ulrichlehner/agent-playbook/issues/295)) ([d2e029d](https://github.com/ulrichlehner/agent-playbook/commit/d2e029d19050f2d798adab52620b5a5d05500a87))

## [0.52.0](https://github.com/ulrichlehner/agent-playbook/compare/v0.51.2...v0.52.0) (2026-12-17)


### Features

* **github-setup:** allow merge commits for repos that merge an upstream ([#288](https://github.com/ulrichlehner/agent-playbook/issues/288)) ([4dcc754](https://github.com/ulrichlehner/agent-playbook/commit/4dcc754e62bb5e5c01f5ab7be960ddae2e4b60c5))

## [0.51.2](https://github.com/ulrichlehner/agent-playbook/compare/v0.51.1...v0.51.2) (2026-12-17)


### Bug Fixes

* **install:** ignore .env and keep task secrets there ([#286](https://github.com/ulrichlehner/agent-playbook/issues/286)) ([4e68f16](https://github.com/ulrichlehner/agent-playbook/commit/4e68f169a650642f6e8a1c30390bf6f166764da5))
* **install:** ignore .Trash-*/ next to .DS_Store ([#284](https://github.com/ulrichlehner/agent-playbook/issues/284)) ([552100a](https://github.com/ulrichlehner/agent-playbook/commit/552100a4315934d532ad2c755fdc887a9b9ff42f))

## [0.51.1](https://github.com/ulrichlehner/agent-playbook/compare/v0.51.0...v0.51.1) (2026-12-17)


### Bug Fixes

* **sandbox:** no zsh new-user wizard in tasks and terminals ([#282](https://github.com/ulrichlehner/agent-playbook/issues/282)) ([8acea7d](https://github.com/ulrichlehner/agent-playbook/commit/8acea7d2e45f0b8319f09bac4e62022a6e70626b))

## [0.51.0](https://github.com/ulrichlehner/agent-playbook/compare/v0.50.5...v0.51.0) (2026-12-17)


### Features

* **kit:** keep the release PR a draft until it is safe to merge ([#275](https://github.com/ulrichlehner/agent-playbook/issues/275)) ([d8888a2](https://github.com/ulrichlehner/agent-playbook/commit/d8888a2e32b06fa7067048a4109c1cde610f0f4a))


### Bug Fixes

* **deps:** bump docker/library/node from `c54438b` to `4a58077` in /kit/.agents/sandbox ([#277](https://github.com/ulrichlehner/agent-playbook/issues/277)) ([d0bdd0d](https://github.com/ulrichlehner/agent-playbook/commit/d0bdd0d898a3a600409da9a7565593989688b341))
* **deps:** bump the sandbox-tools group in /kit/.agents/sandbox with 3 updates ([#279](https://github.com/ulrichlehner/agent-playbook/issues/279)) ([11a96bd](https://github.com/ulrichlehner/agent-playbook/commit/11a96bd0953797f82e851d75fa7664f146543b08))
* **devcontainer:** name the dev container after the project ([#281](https://github.com/ulrichlehner/agent-playbook/issues/281)) ([4062349](https://github.com/ulrichlehner/agent-playbook/commit/4062349a10fcd886aa4c62b9dcb87521172241c7))
* **kit:** wait for release-please before release-ready gives up ([#280](https://github.com/ulrichlehner/agent-playbook/issues/280)) ([6452358](https://github.com/ulrichlehner/agent-playbook/commit/64523584fd25c9e86c900dd0f9a6dba6ed5b78a0))

## [0.50.5](https://github.com/ulrichlehner/agent-playbook/compare/v0.50.4...v0.50.5) (2026-12-15)


### Bug Fixes

* **deps:** bump the sandbox-tools group in /kit/.agents/sandbox with 2 updates ([#269](https://github.com/ulrichlehner/agent-playbook/issues/269)) ([7cc1a8c](https://github.com/ulrichlehner/agent-playbook/commit/7cc1a8c4c6b1d209dc284aa75f39feac405b09e8))
* **devcontainer:** fail the check when the Zed settings are missing ([#271](https://github.com/ulrichlehner/agent-playbook/issues/271)) ([13b9a34](https://github.com/ulrichlehner/agent-playbook/commit/13b9a3459b78242a9322266a3db324aaea011b96))
* **kit:** show skill descriptions in Codex 0.176 and later ([#273](https://github.com/ulrichlehner/agent-playbook/issues/273)) ([4935d48](https://github.com/ulrichlehner/agent-playbook/commit/4935d488666418e87f99f4c0601657414ebab5e1))

## [0.50.4](https://github.com/ulrichlehner/agent-playbook/compare/v0.50.3...v0.50.4) (2026-12-13)


### Bug Fixes

* **devcontainer:** free runner disk before the dev container check ([#266](https://github.com/ulrichlehner/agent-playbook/issues/266)) ([3803c1c](https://github.com/ulrichlehner/agent-playbook/commit/3803c1cb122b339293dc9261bbc4a4ced8b3082c))

## [0.50.3](https://github.com/ulrichlehner/agent-playbook/compare/v0.50.2...v0.50.3) (2026-12-12)


### Bug Fixes

* **devcontainer:** open in Zed with a root start and a stable uid ([#260](https://github.com/ulrichlehner/agent-playbook/issues/260)) ([f77c018](https://github.com/ulrichlehner/agent-playbook/commit/f77c01808f4eb56b0972cddfb301ac73db0e9c68))
* **git-hygiene:** keep tidy off a branch the agent just switched to ([#263](https://github.com/ulrichlehner/agent-playbook/issues/263)) ([7afd04b](https://github.com/ulrichlehner/agent-playbook/commit/7afd04bac802fdb8c08cc14b00c19b09f56d6e40))
* **update:** do UPDATING.md steps on the update PR's branch ([#265](https://github.com/ulrichlehner/agent-playbook/issues/265)) ([699b08d](https://github.com/ulrichlehner/agent-playbook/commit/699b08de1b746c37ac3fe1be9dbf67bd26c3b57b))

## [0.50.2](https://github.com/ulrichlehner/agent-playbook/compare/v0.50.1...v0.50.2) (2026-12-12)


### Bug Fixes

* **devcontainer:** hand the login volume to node in Zed too ([#257](https://github.com/ulrichlehner/agent-playbook/issues/257)) ([19591a6](https://github.com/ulrichlehner/agent-playbook/commit/19591a630a2a2da2eaa6b4c4a042fc62307d5c90))
* **github-setup:** never auto-merge when the rules API refuses ([#258](https://github.com/ulrichlehner/agent-playbook/issues/258)) ([82e637a](https://github.com/ulrichlehner/agent-playbook/commit/82e637ab69c1eb8adecb22d83159106021ebb60b))

## [0.50.1](https://github.com/ulrichlehner/agent-playbook/compare/v0.50.0...v0.50.1) (2026-12-12)


### Bug Fixes

* **sandbox:** reach GitHub over HTTPS with the gh login ([#254](https://github.com/ulrichlehner/agent-playbook/issues/254)) ([2185a83](https://github.com/ulrichlehner/agent-playbook/commit/2185a834e6c507c8ff92706249d3a34f20a414a1))

## [0.50.0](https://github.com/ulrichlehner/agent-playbook/compare/v0.49.0...v0.50.0) (2026-12-12)


### Features

* **sandbox:** Tab completion for ./agent in the dev container ([#252](https://github.com/ulrichlehner/agent-playbook/issues/252)) ([f6f7452](https://github.com/ulrichlehner/agent-playbook/commit/f6f74525a5aa66725d851a71a38e4f488d9eb513))

## [0.49.0](https://github.com/ulrichlehner/agent-playbook/compare/v0.48.1...v0.49.0) (2026-12-12)


### Features

* **kit:** build small changes at once, one PR per change ([#240](https://github.com/ulrichlehner/agent-playbook/issues/240)) ([a8bf2d3](https://github.com/ulrichlehner/agent-playbook/commit/a8bf2d3e6ae616f44563495e773d8155087b56db))
* **kit:** show the real context load and warn on large project rules ([#244](https://github.com/ulrichlehner/agent-playbook/issues/244)) ([ce4fa34](https://github.com/ulrichlehner/agent-playbook/commit/ce4fa3495e043ca8b6d8e1209a37c0647fb2e9c3))


### Bug Fixes

* **deps:** bump @anthropic-ai/claude-code to 2.1.339 in the sandbox ([#239](https://github.com/ulrichlehner/agent-playbook/issues/239)) ([0bf1309](https://github.com/ulrichlehner/agent-playbook/commit/0bf130934b96a926c2d159f9f84e5a5e1e921bd3))
* **installer:** set up only the harnesses a project uses ([#243](https://github.com/ulrichlehner/agent-playbook/issues/243)) ([e29d725](https://github.com/ulrichlehner/agent-playbook/commit/e29d7259993d5e3813f10d5b4ce42ba2c33e8268))
* **kit:** closing block keeps its dashes, session start adds no noise ([#247](https://github.com/ulrichlehner/agent-playbook/issues/247)) ([6246304](https://github.com/ulrichlehner/agent-playbook/commit/62463049dc9ec0f104b97c3f2d058316c7b69a95))
* **kit:** file upstream reports only for the playbook's maintainer ([#236](https://github.com/ulrichlehner/agent-playbook/issues/236)) ([77005a9](https://github.com/ulrichlehner/agent-playbook/commit/77005a9bfaf9a8ce47e62f9cb933449e9768d845))
* **kit:** quiet, fast session start and no false reminders ([#233](https://github.com/ulrichlehner/agent-playbook/issues/233)) ([5b90440](https://github.com/ulrichlehner/agent-playbook/commit/5b90440ae66e83a489c7ca4fe7632acf242deedb))
* **kit:** session start writes nothing, closing block form in rule 2 ([#248](https://github.com/ulrichlehner/agent-playbook/issues/248)) ([d05e9ff](https://github.com/ulrichlehner/agent-playbook/commit/d05e9ffd826807a0ff17318816a8ba494a6a29ae))
* **kit:** test-first rule sits in the project's Tests section ([#251](https://github.com/ulrichlehner/agent-playbook/issues/251)) ([03e3cf4](https://github.com/ulrichlehner/agent-playbook/commit/03e3cf453f911aa95730605f055e0ae23ec27151))
* **kit:** update PRs stay safe to merge, Dependabot skips workflows ([#234](https://github.com/ulrichlehner/agent-playbook/issues/234)) ([192f18c](https://github.com/ulrichlehner/agent-playbook/commit/192f18c624bfdbb73b7dee30104ed6481f532a25))

## [0.48.1](https://github.com/ulrichlehner/agent-playbook/compare/v0.48.0...v0.48.1) (2026-12-09)


### Bug Fixes

* **kit:** keep finished update PRs and ignore devcontainer comments ([#229](https://github.com/ulrichlehner/agent-playbook/issues/229)) ([d5420d3](https://github.com/ulrichlehner/agent-playbook/commit/d5420d39072606a9562e36100e0a5eaaf5dfd102))
* **kit:** status answers and plan replies follow their own format ([#226](https://github.com/ulrichlehner/agent-playbook/issues/226)) ([3400ea6](https://github.com/ulrichlehner/agent-playbook/commit/3400ea6b68ee937b7a22d9dc36acdc5fa0c8577f))
* **kit:** the step line comes first, also in a first session ([#230](https://github.com/ulrichlehner/agent-playbook/issues/230)) ([8cee60b](https://github.com/ulrichlehner/agent-playbook/commit/8cee60ba064fee81716839879c7072ff9ee6bff1))
* **kit:** update PR says to wait while workflows are pending ([#232](https://github.com/ulrichlehner/agent-playbook/issues/232)) ([2bc829d](https://github.com/ulrichlehner/agent-playbook/commit/2bc829da67d2ca5bc1e1323d994ad2d81d3bfce9))

## [0.48.0](https://github.com/ulrichlehner/agent-playbook/compare/v0.47.0...v0.48.0) (2026-12-08)


### ⚠ BREAKING CHANGES

* **update:** remove migrations; updates replace the managed files ([#213](https://github.com/ulrichlehner/agent-playbook/issues/213))

### Features

* **evals:** run eval tasks headless, with and without the kit ([#217](https://github.com/ulrichlehner/agent-playbook/issues/217)) ([b6411b9](https://github.com/ulrichlehner/agent-playbook/commit/b6411b90f4a6773c989142daad684047fa5e76ec))
* **guides:** GitHub setup becomes a guide; one answer adopts all ([#216](https://github.com/ulrichlehner/agent-playbook/issues/216)) ([f6cfc21](https://github.com/ulrichlehner/agent-playbook/commit/f6cfc21e65240fc6ef362cde1e553443ebf2bdf1))
* **kit:** delegation leaves the rule block; rule 3 drops rank claim ([#222](https://github.com/ulrichlehner/agent-playbook/issues/222)) ([ddfaff6](https://github.com/ulrichlehner/agent-playbook/commit/ddfaff69c564f98e75a37a48a3cf14c11468fce8))
* **session-start:** at most three items, optional offers made once ([#215](https://github.com/ulrichlehner/agent-playbook/issues/215)) ([baf6756](https://github.com/ulrichlehner/agent-playbook/commit/baf67567cc5d308cef2d6e4a60374db4fccfb405))
* **update:** remove migrations; updates replace the managed files ([#213](https://github.com/ulrichlehner/agent-playbook/issues/213)) ([4c22c3f](https://github.com/ulrichlehner/agent-playbook/commit/4c22c3fa737a03acdb4f0b2587950a5b4f1f05bb))

## [0.47.0](https://github.com/ulrichlehner/agent-playbook/compare/v0.46.0...v0.47.0) (2026-12-08)


### Features

* **review-comments:** every review thread gets a reply, checked in CI ([#209](https://github.com/ulrichlehner/agent-playbook/issues/209)) ([e97f65d](https://github.com/ulrichlehner/agent-playbook/commit/e97f65d1e61b623c39c02958750c0426f70e10cf))

## [0.46.0](https://github.com/ulrichlehner/agent-playbook/compare/v0.45.0...v0.46.0) (2026-12-08)


### Features

* **session-start:** start held checks of the playbook update PR ([#207](https://github.com/ulrichlehner/agent-playbook/issues/207)) ([f3240fc](https://github.com/ulrichlehner/agent-playbook/commit/f3240fc738997436eaed29dbf2d904a4190c141a))

## [0.45.0](https://github.com/ulrichlehner/agent-playbook/compare/v0.44.0...v0.45.0) (2026-12-08)


### Features

* **installer:** ignore macOS .DS_Store files in every project ([#204](https://github.com/ulrichlehner/agent-playbook/issues/204)) ([36128a3](https://github.com/ulrichlehner/agent-playbook/commit/36128a30ee646db0a6a0fb975f8af83872fcb226))

## [0.44.0](https://github.com/ulrichlehner/agent-playbook/compare/v0.43.0...v0.44.0) (2026-12-08)


### Features

* **pr:** no conditional ready, and port plans carry their tests ([#202](https://github.com/ulrichlehner/agent-playbook/issues/202)) ([d30c230](https://github.com/ulrichlehner/agent-playbook/commit/d30c230ed1b358abf44814429b38eae42fbca98f))

## [0.43.0](https://github.com/ulrichlehner/agent-playbook/compare/v0.42.0...v0.43.0) (2026-12-07)


### Features

* **ui-design:** spacing that shows grouping, checked visually ([#198](https://github.com/ulrichlehner/agent-playbook/issues/198)) ([40a3b7d](https://github.com/ulrichlehner/agent-playbook/commit/40a3b7d17ec482e0863e2a86db9eb52beff5e052))


### Bug Fixes

* **deps:** weekly self-update, Starship 1.28.0 and kit action pins ([#199](https://github.com/ulrichlehner/agent-playbook/issues/199)) ([2553dd3](https://github.com/ulrichlehner/agent-playbook/commit/2553dd3e59e8dd91e9d2a781c06cdae67b882a10))

## [0.42.0](https://github.com/ulrichlehner/agent-playbook/compare/v0.41.0...v0.42.0) (2026-12-07)


### Features

* **pr:** re-run dependency checks after the dependency merges ([#192](https://github.com/ulrichlehner/agent-playbook/issues/192)) ([77ec3a1](https://github.com/ulrichlehner/agent-playbook/commit/77ec3a13e3b183e06e4876c85aec5bacb45d416a))


### Bug Fixes

* **sandbox:** keep VS Code terminal history in the project ([#193](https://github.com/ulrichlehner/agent-playbook/issues/193)) ([63d2f55](https://github.com/ulrichlehner/agent-playbook/commit/63d2f55618be5e27c0e2ff6ba76049b69758f508))

## [0.41.0](https://github.com/ulrichlehner/agent-playbook/compare/v0.40.1...v0.41.0) (2026-12-07)


### Features

* **agents:** guide the user without any docs ([#186](https://github.com/ulrichlehner/agent-playbook/issues/186)) ([8ce7810](https://github.com/ulrichlehner/agent-playbook/commit/8ce7810de177814dca0f4b5d293cf52c3627683b))
* **github-setup:** ask only when GitHub settings drift ([#189](https://github.com/ulrichlehner/agent-playbook/issues/189)) ([1201fcd](https://github.com/ulrichlehner/agent-playbook/commit/1201fcdb0bfbb9660ad391e58b25103f2b56183d))
* **pr:** agents fix red PR checks before they stop ([#185](https://github.com/ulrichlehner/agent-playbook/issues/185)) ([b6f19d4](https://github.com/ulrichlehner/agent-playbook/commit/b6f19d4ca1de5623dfbd96c108b0716f30524708))
* **pr:** flag PRs that a merge left in conflict ([#191](https://github.com/ulrichlehner/agent-playbook/issues/191)) ([cffb0f7](https://github.com/ulrichlehner/agent-playbook/commit/cffb0f7ab8c21f7d6e04a40746dc745f533e7a9e))


### Bug Fixes

* **pr:** catch red PR checks and conflicts in cloud sessions ([#190](https://github.com/ulrichlehner/agent-playbook/issues/190)) ([953ce89](https://github.com/ulrichlehner/agent-playbook/commit/953ce89b34b6537a5a131c4e7296cda39676d2f9))

## [0.40.1](https://github.com/ulrichlehner/agent-playbook/compare/v0.40.0...v0.40.1) (2026-12-07)


### Bug Fixes

* **agents:** make rule 14 a standing user request ([#180](https://github.com/ulrichlehner/agent-playbook/issues/180)) ([df2c964](https://github.com/ulrichlehner/agent-playbook/commit/df2c96455cda03c54af44d120b1e306e96e5d389))
* **retro:** keep the prefilled report link whole ([#178](https://github.com/ulrichlehner/agent-playbook/issues/178)) ([cb09276](https://github.com/ulrichlehner/agent-playbook/commit/cb0927626aacfa8595fb12855a98a04eeca145e8))

## [0.40.0](https://github.com/ulrichlehner/agent-playbook/compare/v0.39.4...v0.40.0) (2026-12-07)


### Features

* **retro:** agents report playbook problems upstream on their own ([#175](https://github.com/ulrichlehner/agent-playbook/issues/175)) ([98f8cce](https://github.com/ulrichlehner/agent-playbook/commit/98f8ccebcfe1d5075cd4156181e25d8bf5c0cc69))

## [0.39.4](https://github.com/ulrichlehner/agent-playbook/compare/v0.39.3...v0.39.4) (2026-12-07)


### Bug Fixes

* **devcontainer:** skip the editor check on release PRs ([#172](https://github.com/ulrichlehner/agent-playbook/issues/172)) ([dde55f2](https://github.com/ulrichlehner/agent-playbook/commit/dde55f277bf93143aae6f13fa20f071c88584b80))

## [0.39.3](https://github.com/ulrichlehner/agent-playbook/compare/v0.39.2...v0.39.3) (2026-12-07)


### Bug Fixes

* **devcontainer:** check the editor's remoteUser, not always node ([#170](https://github.com/ulrichlehner/agent-playbook/issues/170)) ([d37f428](https://github.com/ulrichlehner/agent-playbook/commit/d37f42853b9b830b7e97df73841b8d9bbc1b1fd4)), closes [#169](https://github.com/ulrichlehner/agent-playbook/issues/169)

## [0.39.2](https://github.com/ulrichlehner/agent-playbook/compare/v0.39.1...v0.39.2) (2026-12-07)


### Bug Fixes

* **dependabot:** hold Docker updates that change the runtime suffix ([#168](https://github.com/ulrichlehner/agent-playbook/issues/168)) ([21472fa](https://github.com/ulrichlehner/agent-playbook/commit/21472fa59585523649c063394aeaf97ad9f4fe82))
* **devcontainer:** fix login volume owner at start, prove it in CI ([#162](https://github.com/ulrichlehner/agent-playbook/issues/162)) ([a33d2fe](https://github.com/ulrichlehner/agent-playbook/commit/a33d2fea355a4e5e0ab8e1293fc11cc053036dcf))
* **pr:** wait for green checks before calling a PR ready ([#163](https://github.com/ulrichlehner/agent-playbook/issues/163)) ([6f32651](https://github.com/ulrichlehner/agent-playbook/commit/6f32651566ca30135182397a3fac0ec99e5bc7b1))

## [0.39.1](https://github.com/ulrichlehner/agent-playbook/compare/v0.39.0...v0.39.1) (2026-12-06)


### Bug Fixes

* **agent:** share the login volume with VS Code on macOS ([#159](https://github.com/ulrichlehner/agent-playbook/issues/159)) ([967bccf](https://github.com/ulrichlehner/agent-playbook/commit/967bccfde197dfa59dab0e9cb064207dfab169e6))
* **devcontainer:** start as root so host Docker works in the editor ([#158](https://github.com/ulrichlehner/agent-playbook/issues/158)) ([2e5bf35](https://github.com/ulrichlehner/agent-playbook/commit/2e5bf353ff8beddfc31cf99c72f0174ecd75fa86))

## [0.39.0](https://github.com/ulrichlehner/agent-playbook/compare/v0.38.0...v0.39.0) (2026-12-06)


### Features

* keep the playbook lean with token budgets and drift checks ([#155](https://github.com/ulrichlehner/agent-playbook/issues/155)) ([457819a](https://github.com/ulrichlehner/agent-playbook/commit/457819af732a07ac27d0e2defaf0e92076debf0a))

## [0.38.0](https://github.com/ulrichlehner/agent-playbook/compare/v0.37.0...v0.38.0) (2026-12-06)


### Features

* **maintain:** fit stacks that apply minor and patch updates themselves ([#152](https://github.com/ulrichlehner/agent-playbook/issues/152)) ([16fcd4f](https://github.com/ulrichlehner/agent-playbook/commit/16fcd4ff9ea9b99b8d07721b9bade05f59d2f040))

## [0.37.0](https://github.com/ulrichlehner/agent-playbook/compare/v0.36.0...v0.37.0) (2026-12-06)


### Features

* **installer:** refresh OpenSpec skills on playbook updates ([#150](https://github.com/ulrichlehner/agent-playbook/issues/150)) ([4acfeba](https://github.com/ulrichlehner/agent-playbook/commit/4acfebaf8214fe4a86db751106a96dcfdec04baf))


### Bug Fixes

* **dependabot:** merge only when the base branch requires checks ([#147](https://github.com/ulrichlehner/agent-playbook/issues/147)) ([19ec4e6](https://github.com/ulrichlehner/agent-playbook/commit/19ec4e6ba980cfc28dd60d695f19b8c90351e2aa))
* **testing:** open the Docker socket before devcontainers/ci ([#148](https://github.com/ulrichlehner/agent-playbook/issues/148)) ([fc21ff4](https://github.com/ulrichlehner/agent-playbook/commit/fc21ff43d8fb1b3d712cebeec5bc4f250fcd74d3))

## [0.36.0](https://github.com/ulrichlehner/agent-playbook/compare/v0.35.0...v0.36.0) (2026-12-06)


### Features

* Codex hooks, dependency skip, brand build off the host ([#143](https://github.com/ulrichlehner/agent-playbook/issues/143)) ([24136d3](https://github.com/ulrichlehner/agent-playbook/commit/24136d36b0e6d3cfcc50cb145611c7aafe558fd5))


### Bug Fixes

* **github-setup:** report auto-merge as GitHub keeps it ([#141](https://github.com/ulrichlehner/agent-playbook/issues/141)) ([9c0f276](https://github.com/ulrichlehner/agent-playbook/commit/9c0f276ce6311e67e46ac80725da23e35fa2a87f))

## [0.35.0](https://github.com/ulrichlehner/agent-playbook/compare/v0.34.1...v0.35.0) (2026-12-06)


### Features

* **pr:** open every PR with a context paragraph ([#138](https://github.com/ulrichlehner/agent-playbook/issues/138)) ([4a31356](https://github.com/ulrichlehner/agent-playbook/commit/4a3135615c6ac4390b70d86e47bd1361a25023ca))


### Bug Fixes

* **dev-tooling:** accept a launcher that is a task in Zed ([#137](https://github.com/ulrichlehner/agent-playbook/issues/137)) ([3e73f97](https://github.com/ulrichlehner/agent-playbook/commit/3e73f97c242cbf808342afb341d0a9aee8c1945a))

## [0.34.1](https://github.com/ulrichlehner/agent-playbook/compare/v0.34.0...v0.34.1) (2026-12-06)


### Bug Fixes

* skip the ruleset when the GitHub plan has none ([#134](https://github.com/ulrichlehner/agent-playbook/issues/134)) ([3c9568e](https://github.com/ulrichlehner/agent-playbook/commit/3c9568e263c49b751553e1a573f609e300cb49c7))

## [0.34.0](https://github.com/ulrichlehner/agent-playbook/compare/v0.33.0...v0.34.0) (2026-12-06)


### Features

* keep PRs and review threads current ([#132](https://github.com/ulrichlehner/agent-playbook/issues/132)) ([a285b8b](https://github.com/ulrichlehner/agent-playbook/commit/a285b8b284df30c6586c2c75f99e1a3af7c36035))

## [0.33.0](https://github.com/ulrichlehner/agent-playbook/compare/v0.32.0...v0.33.0) (2026-12-05)


### Features

* **write-docs:** make text for people sound human and check dashes ([#128](https://github.com/ulrichlehner/agent-playbook/issues/128)) ([fd75540](https://github.com/ulrichlehner/agent-playbook/commit/fd755408b961c3f1f9fa87a1fc712609b83c7c6f))

## [0.32.0](https://github.com/ulrichlehner/agent-playbook/compare/v0.31.0...v0.32.0) (2026-12-05)


### Features

* **agents:** main model plans, cheaper sub-agents do the work ([#125](https://github.com/ulrichlehner/agent-playbook/issues/125)) ([14c98d7](https://github.com/ulrichlehner/agent-playbook/commit/14c98d77d5aec938eb0789552b8d8cf76f753722))
* **pr:** make PR descriptions scannable with a bold summary first ([#126](https://github.com/ulrichlehner/agent-playbook/issues/126)) ([68743a8](https://github.com/ulrichlehner/agent-playbook/commit/68743a853bcdcf0a7032913b84ba9611d0d7050d))

## [0.31.0](https://github.com/ulrichlehner/agent-playbook/compare/v0.30.0...v0.31.0) (2026-12-05)


### Features

* **spec-flow:** no code before the user agrees to the plan ([#122](https://github.com/ulrichlehner/agent-playbook/issues/122)) ([8ba497b](https://github.com/ulrichlehner/agent-playbook/commit/8ba497b1ba7b246d2cb51b3d87829d6b3262671a))

## [0.30.0](https://github.com/ulrichlehner/agent-playbook/compare/v0.29.2...v0.30.0) (2026-12-05)


### Features

* **agent:** follow devcontainer.json build context and host Docker ([#120](https://github.com/ulrichlehner/agent-playbook/issues/120)) ([5cad6be](https://github.com/ulrichlehner/agent-playbook/commit/5cad6be68b2f93a32b65e487b551eddedbfc616c))

## [0.29.2](https://github.com/ulrichlehner/agent-playbook/compare/v0.29.1...v0.29.2) (2026-12-05)


### Bug Fixes

* **github-setup:** say what each menu option does, and no advice as Next ([#118](https://github.com/ulrichlehner/agent-playbook/issues/118)) ([2d0a544](https://github.com/ulrichlehner/agent-playbook/commit/2d0a544e9358787b16a52653121fe7d759f73a4e))

## [0.29.1](https://github.com/ulrichlehner/agent-playbook/compare/v0.29.0...v0.29.1) (2026-12-05)


### Bug Fixes

* **agent:** wait for a new release's image instead of building it ([#116](https://github.com/ulrichlehner/agent-playbook/issues/116)) ([552da5a](https://github.com/ulrichlehner/agent-playbook/commit/552da5a10f8691d8497eb56972df412441689cc9))

## [0.29.0](https://github.com/ulrichlehner/agent-playbook/compare/v0.28.0...v0.29.0) (2026-12-05)


### Features

* **pr:** keep PR descriptions short and plain like a reply ([#114](https://github.com/ulrichlehner/agent-playbook/issues/114)) ([3243c47](https://github.com/ulrichlehner/agent-playbook/commit/3243c47d399dee3dbc165f9d631de326f3c9b0de))


### Bug Fixes

* **agent:** hand the login volume to the host user before each run ([#113](https://github.com/ulrichlehner/agent-playbook/issues/113)) ([cf3f456](https://github.com/ulrichlehner/agent-playbook/commit/cf3f45612c5da129fafc3dfcc6f470ac47f243a5))

## [0.28.0](https://github.com/ulrichlehner/agent-playbook/compare/v0.27.0...v0.28.0) (2026-12-05)


### Features

* **pr:** check PR title and description in every project ([#110](https://github.com/ulrichlehner/agent-playbook/issues/110)) ([b43dcfe](https://github.com/ulrichlehner/agent-playbook/commit/b43dcfe53995da1fe3077fdca14a829eb287e68a))

## [0.27.0](https://github.com/ulrichlehner/agent-playbook/compare/v0.26.0...v0.27.0) (2026-12-05)


### Features

* make terminal steps interactive, agents run the rest ([#106](https://github.com/ulrichlehner/agent-playbook/issues/106)) ([a3861e5](https://github.com/ulrichlehner/agent-playbook/commit/a3861e5a3d699b592fee69534ab443fe62f6de92))


### Bug Fixes

* **guides:** restore UX details lost in the move to the UI guide ([#107](https://github.com/ulrichlehner/agent-playbook/issues/107)) ([39b1e31](https://github.com/ulrichlehner/agent-playbook/commit/39b1e31fa2d9b1ac1ce44d083e2239a297e547c1))

## [0.26.0](https://github.com/ulrichlehner/agent-playbook/compare/v0.25.1...v0.26.0) (2026-12-05)


### Features

* **guides:** add UX rules and UI pitfalls from real projects ([#103](https://github.com/ulrichlehner/agent-playbook/issues/103)) ([ea04672](https://github.com/ulrichlehner/agent-playbook/commit/ea046725cb34fce7b8ccdf4b425d460d41ac69d3))


### Bug Fixes

* find red main, stale status and unfinished update PRs at session start ([#102](https://github.com/ulrichlehner/agent-playbook/issues/102)) ([12a1497](https://github.com/ulrichlehner/agent-playbook/commit/12a14975891ad0101be94c5d53113bbac1b47cc3))
* **github-setup:** reuse an existing GitHub login and skip the automerge helper check ([#105](https://github.com/ulrichlehner/agent-playbook/issues/105)) ([a07e340](https://github.com/ulrichlehner/agent-playbook/commit/a07e340c559d7883e2bc6c059b9fda17aeb1bf87))

## [0.25.1](https://github.com/ulrichlehner/agent-playbook/compare/v0.25.0...v0.25.1) (2026-12-05)


### Bug Fixes

* **guides:** keep guides a project already meets, and say what each answer does ([#100](https://github.com/ulrichlehner/agent-playbook/issues/100)) ([d3f0f2e](https://github.com/ulrichlehner/agent-playbook/commit/d3f0f2e27b31e84dc164c63751931770f7acd4e5))

## [0.25.0](https://github.com/ulrichlehner/agent-playbook/compare/v0.24.0...v0.25.0) (2026-12-05)


### ⚠ BREAKING CHANGES

* small core plus optional guides, offered until decided ([#98](https://github.com/ulrichlehner/agent-playbook/issues/98))

### Features

* small core plus optional guides, offered until decided ([#98](https://github.com/ulrichlehner/agent-playbook/issues/98)) ([3d7076d](https://github.com/ulrichlehner/agent-playbook/commit/3d7076dbf2bd57096cdc1e699ad95083f07502c0))

## [0.24.0](https://github.com/ulrichlehner/agent-playbook/compare/v0.23.0...v0.24.0) (2026-12-05)


### Features

* **communicate:** replies that render well in every harness ([#95](https://github.com/ulrichlehner/agent-playbook/issues/95)) ([cbc5750](https://github.com/ulrichlehner/agent-playbook/commit/cbc5750022c1bbf51768f678a1c5da331bb8ba14))

## [0.23.0](https://github.com/ulrichlehner/agent-playbook/compare/v0.22.0...v0.23.0) (2026-12-04)


### Features

* add CI speed standard (fast by default, CI times watched) ([#91](https://github.com/ulrichlehner/agent-playbook/issues/91)) ([33488d5](https://github.com/ulrichlehner/agent-playbook/commit/33488d5b881fba11fb4b816f714968850490c7ae))

## [0.22.0](https://github.com/ulrichlehner/agent-playbook/compare/v0.21.1...v0.22.0) (2026-12-04)


### Features

* add maintenance standard (agents do the upgrade work, the user merges) ([#89](https://github.com/ulrichlehner/agent-playbook/issues/89)) ([76d47e8](https://github.com/ulrichlehner/agent-playbook/commit/76d47e82eaf588a4b798178c9290727adab1461e))

## [0.21.1](https://github.com/ulrichlehner/agent-playbook/compare/v0.21.0...v0.21.1) (2026-12-04)


### Bug Fixes

* offer GitHub setup on the first install only, not on every update ([#85](https://github.com/ulrichlehner/agent-playbook/issues/85)) ([be43b9e](https://github.com/ulrichlehner/agent-playbook/commit/be43b9e2be1159e9d67698eebd46556fae476598))

## [0.21.0](https://github.com/ulrichlehner/agent-playbook/compare/v0.20.0...v0.21.0) (2026-12-04)


### Features

* keep every CI job a required check, for any language ([#83](https://github.com/ulrichlehner/agent-playbook/issues/83)) ([09105e5](https://github.com/ulrichlehner/agent-playbook/commit/09105e54bf0cc750e657ad7bc4918598dc1aa23f))

## [0.20.0](https://github.com/ulrichlehner/agent-playbook/compare/v0.19.0...v0.20.0) (2026-12-04)


### ⚠ BREAKING CHANGES

* breaking migrations are previewed and never applied silently ([#81](https://github.com/ulrichlehner/agent-playbook/issues/81))

### Features

* ./agent version shows the installed playbook version ([#75](https://github.com/ulrichlehner/agent-playbook/issues/75)) ([17cea66](https://github.com/ulrichlehner/agent-playbook/commit/17cea66c31b48beac364a6409c227dda696622fb))
* add testing standard (unit, integration, e2e in the dev container) ([#80](https://github.com/ulrichlehner/agent-playbook/issues/80)) ([d56b876](https://github.com/ulrichlehner/agent-playbook/commit/d56b8769c219d9fc2a0fc6968186f0494b84e996))
* add UI design standard (tokens first, no silent visual change) ([#82](https://github.com/ulrichlehner/agent-playbook/issues/82)) ([ff8bda5](https://github.com/ulrichlehner/agent-playbook/commit/ff8bda5439301dc5bd04c097fb6b4de20191998b))
* breaking migrations are previewed and never applied silently ([#81](https://github.com/ulrichlehner/agent-playbook/issues/81)) ([02825fe](https://github.com/ulrichlehner/agent-playbook/commit/02825fe80663b8b6a2c79ca35c1047775c7da3fd))
* every answer names the next action; open user actions are reminded ([#78](https://github.com/ulrichlehner/agent-playbook/issues/78)) ([d3d5ef2](https://github.com/ulrichlehner/agent-playbook/commit/d3d5ef22e3325dc60e96d1a452d4a4acac8fad9f))
* name the next action and track user actions across the playbook ([#79](https://github.com/ulrichlehner/agent-playbook/issues/79)) ([5975f05](https://github.com/ulrichlehner/agent-playbook/commit/5975f05fc3ffab5ce3a93430e2bc948a3d083757))


### Bug Fixes

* playbook-check no longer fails update PRs on editor configs ([#77](https://github.com/ulrichlehner/agent-playbook/issues/77)) ([192e6aa](https://github.com/ulrichlehner/agent-playbook/commit/192e6aa486f7825db839e341bdf6ff0f43b65cc2))

## [0.19.0](https://github.com/ulrichlehner/agent-playbook/compare/v0.18.1...v0.19.0) (2026-12-04)


### Features

* offer pending migrations at session start after an update ([#73](https://github.com/ulrichlehner/agent-playbook/issues/73)) ([9d73e1a](https://github.com/ulrichlehner/agent-playbook/commit/9d73e1a759e802d0e8b68685237d933f4c7cbfa3))

## [0.18.1](https://github.com/ulrichlehner/agent-playbook/compare/v0.18.0...v0.18.1) (2026-12-04)


### Bug Fixes

* **security:** fewer, actionable security findings ([#71](https://github.com/ulrichlehner/agent-playbook/issues/71)) ([57123fc](https://github.com/ulrichlehner/agent-playbook/commit/57123fc058cd68ae3e4861470e5c1a85d3540278))

## [0.18.0](https://github.com/ulrichlehner/agent-playbook/compare/v0.17.0...v0.18.0) (2026-12-04)


### Features

* drive the OpenSpec flow from the conversation ([#69](https://github.com/ulrichlehner/agent-playbook/issues/69)) ([240b1b2](https://github.com/ulrichlehner/agent-playbook/commit/240b1b2b3376af67482ca50991caa0a2b7e6a2c2))

## [0.17.0](https://github.com/ulrichlehner/agent-playbook/compare/v0.16.0...v0.17.0) (2026-12-04)


### ⚠ BREAKING CHANGES

* publish the image as agent-playbook/devcontainer ([#64](https://github.com/ulrichlehner/agent-playbook/issues/64))

### Features

* ./agent update installs the latest playbook release on demand ([#59](https://github.com/ulrichlehner/agent-playbook/issues/59)) ([d1759b8](https://github.com/ulrichlehner/agent-playbook/commit/d1759b8c13f7b0b7a858c697b4f093fbe36e870d))
* publish the image as agent-playbook/devcontainer ([#64](https://github.com/ulrichlehner/agent-playbook/issues/64)) ([c33d6d7](https://github.com/ulrichlehner/agent-playbook/commit/c33d6d7d408be8045197aeb396943c24325f6bd8))


### Bug Fixes

* **deps:** Bump docker/library/node from 22-bookworm-slim to 26-bookworm-slim in /kit/.agents/sandbox ([#52](https://github.com/ulrichlehner/agent-playbook/issues/52)) ([160e5b0](https://github.com/ulrichlehner/agent-playbook/commit/160e5b07993e9ac4a7702c8cf91325bd5c918f8b))
* **deps:** Bump gitleaks/gitleaks from v8.28.0 to v8.30.1 in /kit/.agents/sandbox in the sandbox-images group ([#51](https://github.com/ulrichlehner/agent-playbook/issues/51)) ([3958148](https://github.com/ulrichlehner/agent-playbook/commit/3958148cb74812d72df72923b604d9092279235b))
* group major Dependabot updates into one PR per ecosystem ([#58](https://github.com/ulrichlehner/agent-playbook/issues/58)) ([e98abba](https://github.com/ulrichlehner/agent-playbook/commit/e98abbad5678d9197106d66cedb34f0c0f55c24f))

## [0.16.0](https://github.com/ulrichlehner/agent-playbook/compare/v0.15.0...v0.16.0) (2026-12-04)


### Features

* dev container with shared editor configs and a fast zsh shell ([#46](https://github.com/ulrichlehner/agent-playbook/issues/46)) ([46a78f2](https://github.com/ulrichlehner/agent-playbook/commit/46a78f2d60c701e79c479ecbc88d21c4e43590b6))
* keep every dependency current with Dependabot and turn on security reports ([#50](https://github.com/ulrichlehner/agent-playbook/issues/50)) ([8ebea05](https://github.com/ulrichlehner/agent-playbook/commit/8ebea05d895a0e531bfc2f1c6656e24b6c40d52f))


### Bug Fixes

* bump the dev container image tag in release PRs ([#48](https://github.com/ulrichlehner/agent-playbook/issues/48)) ([eb89ca9](https://github.com/ulrichlehner/agent-playbook/commit/eb89ca9fa284f866414879e5574d47ccd1d964cf))
* run ./agent directly inside a dev container and keep the GitHub login quiet ([#49](https://github.com/ulrichlehner/agent-playbook/issues/49)) ([39258c3](https://github.com/ulrichlehner/agent-playbook/commit/39258c3c4749463a39875f494b87c68b956c14ff))

## [0.15.0](https://github.com/ulrichlehner/agent-playbook/compare/v0.14.0...v0.15.0) (2026-12-04)


### Features

* scan every PR for secrets with gitleaks ([#44](https://github.com/ulrichlehner/agent-playbook/issues/44)) ([3bba4e9](https://github.com/ulrichlehner/agent-playbook/commit/3bba4e90289904a716661ed6847c522627bb0fc9))

## [0.14.0](https://github.com/ulrichlehner/agent-playbook/compare/v0.13.1...v0.14.0) (2026-12-04)


### Features

* add ./agent uninstall and the intent-not-dictation rule ([#42](https://github.com/ulrichlehner/agent-playbook/issues/42)) ([0e54237](https://github.com/ulrichlehner/agent-playbook/commit/0e542374e561a2d4a9cfb4ff972c8596ae70bc54))

## [0.13.1](https://github.com/ulrichlehner/agent-playbook/compare/v0.13.0...v0.13.1) (2026-12-04)


### Bug Fixes

* **installer:** replace files atomically so updates cannot break the running update script ([#40](https://github.com/ulrichlehner/agent-playbook/issues/40)) ([374c51a](https://github.com/ulrichlehner/agent-playbook/commit/374c51acc1b18c1faad409fbc75b78505830f4bb))

## [0.13.0](https://github.com/ulrichlehner/agent-playbook/compare/v0.12.0...v0.13.0) (2026-12-04)


### ⚠ BREAKING CHANGES

* drop sub-agent roles, model tiers and budgets for one delegation rule ([#35](https://github.com/ulrichlehner/agent-playbook/issues/35))

### Features

* drop sub-agent roles, model tiers and budgets for one delegation rule ([#35](https://github.com/ulrichlehner/agent-playbook/issues/35)) ([4bfecae](https://github.com/ulrichlehner/agent-playbook/commit/4bfecae11e28b6f60f3cb5083de52f76be97876f))


### Bug Fixes

* **github-setup:** stop prompting to update PR branches ([#36](https://github.com/ulrichlehner/agent-playbook/issues/36)) ([1758ee7](https://github.com/ulrichlehner/agent-playbook/commit/1758ee794971bf0e4c5843be29246ab1bf38bb6b))

## [0.12.0](https://github.com/ulrichlehner/agent-playbook/compare/v0.11.0...v0.12.0) (2026-12-04)


### Features

* migrate projects to changed standards and dogfood the playbook ([#33](https://github.com/ulrichlehner/agent-playbook/issues/33)) ([5318f74](https://github.com/ulrichlehner/agent-playbook/commit/5318f740e4a79fd5623dda862b4b55894eb0a8f4))

## [0.11.0](https://github.com/ulrichlehner/agent-playbook/compare/v0.10.0...v0.11.0) (2026-12-04)


### ⚠ BREAKING CHANGES

* **installer:** replace managed playbook files on update and send lessons upstream ([#31](https://github.com/ulrichlehner/agent-playbook/issues/31))

### Features

* **installer:** replace managed playbook files on update and send lessons upstream ([#31](https://github.com/ulrichlehner/agent-playbook/issues/31)) ([6b91411](https://github.com/ulrichlehner/agent-playbook/commit/6b91411b3d93a67dd409a45b249e278b630a64fe))

## [0.10.0](https://github.com/ulrichlehner/agent-playbook/compare/v0.9.0...v0.10.0) (2026-12-04)


### Features

* **git-hygiene:** tidy local branches automatically at session start ([#29](https://github.com/ulrichlehner/agent-playbook/issues/29)) ([008e1df](https://github.com/ulrichlehner/agent-playbook/commit/008e1df6002614548bbda25daace5e0dc2db91cc))

## [0.9.0](https://github.com/ulrichlehner/agent-playbook/compare/v0.8.0...v0.9.0) (2026-12-04)


### Features

* **installer:** update projects automatically when they are in use ([#25](https://github.com/ulrichlehner/agent-playbook/issues/25)) ([78446c9](https://github.com/ulrichlehner/agent-playbook/commit/78446c9938aa0ff04dcc3996b8794122e9b5cc4c))

## [0.8.0](https://github.com/ulrichlehner/agent-playbook/compare/v0.7.0...v0.8.0) (2026-12-04)


### Features

* **pr:** enforce merge order with stacked PRs and a dependencies check ([#22](https://github.com/ulrichlehner/agent-playbook/issues/22)) ([ac0c551](https://github.com/ulrichlehner/agent-playbook/commit/ac0c55165800c2d7e6e40538893056b084775d47))

## [0.7.0](https://github.com/ulrichlehner/agent-playbook/compare/v0.6.0...v0.7.0) (2026-12-04)


### Features

* **skills:** add review-comments to answer and resolve every review thread ([#18](https://github.com/ulrichlehner/agent-playbook/issues/18)) ([66b0168](https://github.com/ulrichlehner/agent-playbook/commit/66b0168ff68efb2d9363bc830f9292f4c1b052af))

## [0.6.0](https://github.com/ulrichlehner/agent-playbook/compare/v0.5.0...v0.6.0) (2026-12-04)


### ⚠ BREAKING CHANGES

* rename the sandbox launcher from ./ap to ./agent ([#11](https://github.com/ulrichlehner/agent-playbook/issues/11))

### Features

* rename the sandbox launcher from ./ap to ./agent ([#11](https://github.com/ulrichlehner/agent-playbook/issues/11)) ([b477e46](https://github.com/ulrichlehner/agent-playbook/commit/b477e4674e840e715b322098bdd0234bab0f353f))
* **self-update:** hand the check to a GitHub coding agent without a secret ([#15](https://github.com/ulrichlehner/agent-playbook/issues/15)) ([cb3eaf0](https://github.com/ulrichlehner/agent-playbook/commit/cb3eaf0782f34cd58189df688247f6d61fb5785f))


### Bug Fixes

* **ci:** skip self-update cleanly when no Claude secret is set ([#13](https://github.com/ulrichlehner/agent-playbook/issues/13)) ([f389c33](https://github.com/ulrichlehner/agent-playbook/commit/f389c33647d1b2644229636d5382d75da30d6f21))

## [0.5.0](https://github.com/ulrichlehner/agent-playbook/compare/v0.4.0...v0.5.0) (2026-12-04)


### Features

* add PR description rules and a GitHub repo setup standard ([b5e8fd9](https://github.com/ulrichlehner/agent-playbook/commit/b5e8fd9432d340a829a0b320535a63c11e10c1d4))
* add PR description rules and a GitHub repo setup standard ([011f5ae](https://github.com/ulrichlehner/agent-playbook/commit/011f5aee9c58bdf6448a5ceea63d250929ee8f77))
* adopt Conventional Commits and SemVer with automated releases ([02c1e59](https://github.com/ulrichlehner/agent-playbook/commit/02c1e5981572e193d1961264199120fac239bf8d))
* adopt Conventional Commits and SemVer with automated releases ([b0021ff](https://github.com/ulrichlehner/agent-playbook/commit/b0021ff846508b5dbab9300a1ab1cf35a0055010))
* **git-hygiene:** add ./ap tidy to keep local branches clean ([#9](https://github.com/ulrichlehner/agent-playbook/issues/9)) ([78786b4](https://github.com/ulrichlehner/agent-playbook/commit/78786b450cdd1d07a72839882a04797f2b9615b5))
* **github-setup:** run the repo setup from one terminal command ([#6](https://github.com/ulrichlehner/agent-playbook/issues/6)) ([5938b53](https://github.com/ulrichlehner/agent-playbook/commit/5938b53b104f8a8ee600a76dff79d5a628185634))


### Bug Fixes

* **release:** tag releases as vX.Y.Z without the component prefix ([#8](https://github.com/ulrichlehner/agent-playbook/issues/8)) ([c0f0155](https://github.com/ulrichlehner/agent-playbook/commit/c0f01551309310fcc2e12a98989661b452ba39cc))

## [0.4.0](https://github.com/ulrichlehner/agent-playbook/compare/agent-playbook-v0.3.0...agent-playbook-v0.4.0) (2026-12-04)


### Features

* **github-setup:** run the repo setup from one terminal command ([#6](https://github.com/ulrichlehner/agent-playbook/issues/6)) ([5938b53](https://github.com/ulrichlehner/agent-playbook/commit/5938b53b104f8a8ee600a76dff79d5a628185634))

## [0.3.0](https://github.com/ulrichlehner/agent-playbook/compare/agent-playbook-v0.2.0...agent-playbook-v0.3.0) (2026-12-04)


### Features

* add PR description rules and a GitHub repo setup standard ([b5e8fd9](https://github.com/ulrichlehner/agent-playbook/commit/b5e8fd9432d340a829a0b320535a63c11e10c1d4))
* add PR description rules and a GitHub repo setup standard ([011f5ae](https://github.com/ulrichlehner/agent-playbook/commit/011f5aee9c58bdf6448a5ceea63d250929ee8f77))
* adopt Conventional Commits and SemVer with automated releases ([02c1e59](https://github.com/ulrichlehner/agent-playbook/commit/02c1e5981572e193d1961264199120fac239bf8d))
* adopt Conventional Commits and SemVer with automated releases ([b0021ff](https://github.com/ulrichlehner/agent-playbook/commit/b0021ff846508b5dbab9300a1ab1cf35a0055010))

## 0.2.0 (2026-12-04)

### Features

* run all agent tools in a sandbox image, started by `./ap` (Apple container, Docker or Podman), with a devcontainer for Codespaces (ADR 0016)

## 0.1.0 (2026-12-04)

### Features

* first playbook: kit (AGENTS.md block, skills, roles, model tiers, STATUS.md, glossary), zero-config installer, 15 ADRs, OpenSpec specs, CI and weekly self-update
