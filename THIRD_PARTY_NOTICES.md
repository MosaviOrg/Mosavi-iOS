# Third-Party Notices

Mosavi iOS is licensed under the GNU Affero General Public License v3.0. This
file lists third-party source code that is included in this repository in
copied or modified form, and the dependencies resolved through Swift Package
Manager, which are distributed under their own licenses (see
[Swift Package Manager dependencies](#swift-package-manager-dependencies)).
The Stream Video SDK is covered by the additional permission in
[LICENSE-EXCEPTION](LICENSE-EXCEPTION).

## Assets made by Mosavi

The following assets were created by Mosavi's in-house designers. They are
Copyright (C) 2026 Mosavi and are distributed under this repository's
license (GNU AGPL v3.0 with the additional permission in LICENSE-EXCEPTION).
They are not third-party material.

- Ringtone: `MOSS/Resource/Audio/call_ringing.m4r`
- Lottie animations in `MOSS/Resource/Lottie/`:
  - `file_downloading.json`
  - `group_call_waiting.json`
  - `like.json`
  - `message_countdown.json`
  - `message_loading.json`
  - `resource_loading.json`
  - `voice_play_black.json`
  - `voice_play_white.json`
  - `voice_record.json`

## QRScanner

- Source: https://github.com/mercari/QRScanner
- License: MIT
- Used in: `MOSS/Module/Mine/QRCode/Scan/QRScannerView.swift`,
  `MOSS/Module/Mine/QRCode/Scan/QRScannerError.swift` (modified)

```text
MIT License

Copyright (c) 2019 Mercari, Inc.

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

## StepSlider

- Source: https://github.com/spromicky/StepSlider
- License: MIT
- Used in: `MOSS/Module/Mine/Settings/General/TextSize/View/StepSlider.h`,
  `MOSS/Module/Mine/Settings/General/TextSize/View/StepSlider.m` (modified)

```text
Copyright (c) 2015 spromicky <spromicky@gmail.com>

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

## Stack Overflow snippet

Code contributed to Stack Overflow since May 2018 is licensed under Creative
Commons Attribution-ShareAlike 4.0 (CC BY-SA 4.0), which Creative Commons lists
as one-way compatible with GPLv3. See https://stackoverflow.com/help/licensing
and https://creativecommons.org/licenses/by-sa/4.0/.

- Status bar tap handling in
  `MOSS/App/UIKit/UIStatusBarManager+CAPHandleTapAction.m`, adapted from
  https://stackoverflow.com/a/59897714/1351469 (posted 2020, CC BY-SA 4.0)

## Swift Package Manager dependencies

The packages below are every entry in
`MOSS.xcworkspace/xcshareddata/swiftpm/Package.resolved` (identical to
`MOSS.xcodeproj/project.xcworkspace/xcshareddata/swiftpm/Package.resolved`),
including transitive dependencies. Versions are the resolved tags, revisions
are the first 12 characters of the pinned commit, and copyright lines are
copied from each package's license file at that commit. When
`Package.resolved` changes, update this section to match. `Package.resolved`
records the whole resolved dependency graph, so this list may include packages
whose products are not linked into the app.

Packages hosted under `MosaviOrg` that are marked as forks keep the upstream
license; the copyright belongs to the upstream authors named in the fork's
license file.

Mosavi's own packages are not third-party material and are not listed below:
MossKit 2.0.2, MossClientCore 0.8.12, MossClientUI 0.3.6, MossNostrKit 0.3.2, MossWebKit 0.2.4. Each is Copyright (C) 2026 Mosavi and licensed under the GNU AGPL
v3.0, like this repository.

### MIT License

| Package | Repository | Version | Revision | License file | Notes |
| --- | --- | --- | --- | --- | --- |
| Alamofire | https://github.com/Alamofire/Alamofire.git | 5.12.2 | `bda9ed57d729` | [LICENSE](https://github.com/Alamofire/Alamofire/blob/bda9ed57d72988a3a2ada33d824583541f86eac6/LICENSE) |  |
| AlertToast | https://github.com/MosaviOrg/AlertToast.git | 1.3.9-fork.master.1 | `f8a61af3a296` | [LICENSE.md](https://github.com/MosaviOrg/AlertToast/blob/f8a61af3a296ae015535912b74cd101c513924bd/LICENSE.md) | Fork of [elai950/AlertToast](https://github.com/elai950/AlertToast), via MosaviOrg/AlertToast |
| BaseAPI | https://github.com/serhii-londar/BaseAPI.git | 0.2.2 | `f861b982abc3` | [LICENSE](https://github.com/serhii-londar/BaseAPI/blob/f861b982abc38b75e2c5332e2e333a9da06bcf6a/LICENSE) |  |
| CombineCocoa | https://github.com/freak4pc/CombineCocoa.git | 0.4.1 | `7300c75ff9e0` | [LICENSE](https://github.com/freak4pc/CombineCocoa/blob/7300c75ff9e072aa7fd0fccefcc88f74aae9bf56/LICENSE) |  |
| crowdin-mobile-sdk-ios | https://github.com/MosaviOrg/crowdin-mobile-sdk-ios.git | 1.16.1-fork.master.1 | `d9f276b5eb54` | [LICENSE](https://github.com/MosaviOrg/crowdin-mobile-sdk-ios/blob/d9f276b5eb54b53b6391896bd0839af863cf2afb/LICENSE) | Fork of [crowdin/mobile-sdk-ios](https://github.com/crowdin/mobile-sdk-ios), via MosaviOrg/crowdin-mobile-sdk-ios |
| CYLTabBarController | https://github.com/MosaviOrg/CYLTabBarController.git | 1.99.64-fork.master.1 | `2e4c75063856` | [LICENSE](https://github.com/MosaviOrg/CYLTabBarController/blob/2e4c750638564c1b6c1b753526a36ddefe38424f/LICENSE) | Fork of [ChenYilong/CYLTabBarController](https://github.com/ChenYilong/CYLTabBarController), via MosaviOrg/CYLTabBarController |
| FSPagerView | https://github.com/MosaviOrg/FSPagerView.git | 0.8.3-fork.master.1 | `edac58c9efe9` | [LICENSE](https://github.com/MosaviOrg/FSPagerView/blob/edac58c9efe9eebfe1b31c8066513484ddcabbd9/LICENSE) | Fork of [WenchaoD/FSPagerView](https://github.com/WenchaoD/FSPagerView), via MosaviOrg/FSPagerView |
| FWPopupView | https://github.com/MosaviOrg/FWPopupView.git | 0.1.1 | `14a2122bf90c` | [LICENSE](https://github.com/MosaviOrg/FWPopupView/blob/14a2122bf90c1ebbfeb67b722d4f77c7e377219b/LICENSE) | Fork of [choiceyou/FWPopupView](https://github.com/choiceyou/FWPopupView), via MosaviOrg/FWPopupView |
| HXPhotoPicker | https://github.com/MosaviOrg/HXPhotoPicker.git | 5.0.5-fork.master.1 | `d71be226109d` | [LICENSE](https://github.com/MosaviOrg/HXPhotoPicker/blob/d71be226109d1ac1b0ae7e6619964b3b8285dece/LICENSE) | Fork of [SilenceLove/HXPhotoPicker](https://github.com/SilenceLove/HXPhotoPicker), via MosaviOrg/HXPhotoPicker |
| ISEmojiView | https://github.com/MosaviOrg/ISEmojiView.git | 0.3.5-fork.master.1 | `75a95f6c20f7` | [LICENSE](https://github.com/MosaviOrg/ISEmojiView/blob/75a95f6c20f74368106beecb688d55b7d1cb1698/LICENSE) | Fork of [isaced/ISEmojiView](https://github.com/isaced/ISEmojiView), via MosaviOrg/ISEmojiView |
| KTVHTTPCache | https://github.com/MosaviOrg/KTVHTTPCache.git | 3.2.0 | `f63fbe184f4c` | [LICENSE](https://github.com/MosaviOrg/KTVHTTPCache/blob/f63fbe184f4ce802f78c110352972a7128b22294/LICENSE) | Fork of [ChangbaDevs/KTVHTTPCache](https://github.com/ChangbaDevs/KTVHTTPCache), via MosaviOrg/KTVHTTPCache |
| LEEAlert | https://github.com/MosaviOrg/LEEAlert.git | 1.8.2-fork.master.1 | `8268e81903db` | [LICENSE](https://github.com/MosaviOrg/LEEAlert/blob/8268e81903dbcb1ec3ba4164579b71692928dfd5/LICENSE) | Fork of [lixiang1994/LEEAlert](https://github.com/lixiang1994/LEEAlert), via MosaviOrg/LEEAlert |
| MJRefresh | https://github.com/CoderMJLee/MJRefresh.git | 3.7.9 | `535d39c86e59` | [LICENSE](https://github.com/CoderMJLee/MJRefresh/blob/535d39c86e592d73f8b8e75f9bf1eda62ca4a4ce/LICENSE) |  |
| Moya | https://github.com/Moya/Moya.git | 15.0.3 | `c263811c1f3d` | [License.md](https://github.com/Moya/Moya/blob/c263811c1f3dbf002be9bd83107f7cdc38992b26/License.md) |  |
| NXNavigationExtension | https://github.com/MosaviOrg/NXNavigationExtension.git | 4.2.7-mosavi.1 | `fbe1aefa11b3` | [LICENSE](https://github.com/MosaviOrg/NXNavigationExtension/blob/fbe1aefa11b3c620b2ec6a1348deadc2bb011a97/LICENSE) | Fork of [l1Dan/NXNavigationExtension](https://github.com/l1Dan/NXNavigationExtension), via MosaviOrg/NXNavigationExtension |
| PhotoBrowser | https://github.com/JiongXing/PhotoBrowser.git | 3.1.6 | `55c16471d56a` | [LICENSE](https://github.com/JiongXing/PhotoBrowser/blob/55c16471d56aec3b1a3c1624828036c880d3e3fd/LICENSE) |  |
| Reachability.swift | https://github.com/ashleymills/Reachability.swift.git | 5.2.4 | `21d1dc412cfe` | [LICENSE](https://github.com/ashleymills/Reachability.swift/blob/21d1dc412cfecbe6e34f1f4c4eb88d3f912654a6/LICENSE) |  |
| ReactiveSwift | https://github.com/ReactiveCocoa/ReactiveSwift.git | 6.7.0 | `c43bae3dac73` | [LICENSE.md](https://github.com/ReactiveCocoa/ReactiveSwift/blob/c43bae3dac73fdd3cb906bd5a1914686ca71ed3c/LICENSE.md) |  |
| RxSwift | https://github.com/ReactiveX/RxSwift.git | 6.10.2 | `132aea4f236c` | [LICENSE.md](https://github.com/ReactiveX/RxSwift/blob/132aea4f236ccadc51590b38af0357a331d51fa2/LICENSE.md) |  |
| SCIndexView | https://github.com/MosaviOrg/SCIndexView.git | 2.2.4-fork.master.1 | `e64907ea7e53` | [LICENSE](https://github.com/MosaviOrg/SCIndexView/blob/e64907ea7e5326f5e410428cd9d6da2fa2d21132/LICENSE) | Fork of [TalkingJourney/SCIndexView](https://github.com/TalkingJourney/SCIndexView), via MosaviOrg/SCIndexView |
| SDWebImage | https://github.com/SDWebImage/SDWebImage.git | 5.21.7 | `2de3a496eaf6` | [LICENSE](https://github.com/SDWebImage/SDWebImage/blob/2de3a496eaf6df9a1312862adcfd54acd73c39c0/LICENSE) |  |
| SDWebImageWebPCoder | https://github.com/SDWebImage/SDWebImageWebPCoder.git | 0.15.0 | `12d83edbcc79` | [LICENSE](https://github.com/SDWebImage/SDWebImageWebPCoder/blob/12d83edbcc795fb7b5c0c3cb74d739108d3357d2/LICENSE) |  |
| secp256k1.swift | https://github.com/GigaBitcoin/secp256k1.swift | 0.19.0 | `e2f4de7caec6` | [LICENSE](https://github.com/GigaBitcoin/secp256k1.swift/blob/e2f4de7caec61e971081d44e73ea6ef20359743b/LICENSE) |  |
| SheetViewController | https://github.com/MosaviOrg/SheetViewController.git | 0.1.0 | `a28acb1fbe8f` | [LICENSE](https://github.com/MosaviOrg/SheetViewController/blob/a28acb1fbe8fb680f245761e27c4cf86779f7343/LICENSE) | Fork of [bananaRanger/SheetViewController](https://github.com/bananaRanger/SheetViewController), via MosaviOrg/SheetViewController |
| SnapKit | https://github.com/SnapKit/SnapKit.git | 5.7.1 | `2842e6e84e82` | [LICENSE](https://github.com/SnapKit/SnapKit/blob/2842e6e84e82eb9a8dac0100ca90d9444b0307f4/LICENSE) |  |
| SwiftLintPlugins | https://github.com/SimplyDanny/SwiftLintPlugins | 0.65.1 | `ef7d692fc670` | [LICENSE](https://github.com/SimplyDanny/SwiftLintPlugins/blob/ef7d692fc6706e8f5628e26bcafaefa445c58a97/LICENSE) | Build tool plugin (SwiftLint); runs at build time and is not linked into the app |
| TOCropViewController | https://github.com/TimOliver/TOCropViewController.git | 3.2.0 | `9782ecf30b5d` | [LICENSE](https://github.com/TimOliver/TOCropViewController/blob/9782ecf30b5d16dfc95c89c939180adf457a2e82/LICENSE) |  |
| UITextView-Placeholder | https://github.com/devxoul/UITextView-Placeholder.git | 1.5.0 | `1844585d189f` | [LICENSE](https://github.com/devxoul/UITextView-Placeholder/blob/1844585d189f4c753b9bfc1e6a617baa34c66439/LICENSE) |  |
| YYText | https://github.com/MosaviOrg/YYText.git | 0.1.1 | `52dd3ee61a55` | [LICENSE](https://github.com/MosaviOrg/YYText/blob/52dd3ee61a552142ff209152ae6a772d6cd27925/LICENSE) | Fork of [discord/YYText](https://github.com/discord/YYText), via MosaviOrg/YYText |

The GoogleUtilities license file (see the Apache License 2.0 table) also
contains an MIT-licensed component; its copyright line is included below.

Copyright notices:

```text
Alamofire: Copyright (c) 2014-2022 Alamofire Software Foundation (http://alamofire.org/)
AlertToast: Copyright (c) 2021 Elai Zuberman
BaseAPI: Copyright (c) 2018 serhii-londar <serhii.londar@gmail.com>
CombineCocoa: Copyright (c) 2019 Shai Mishali
crowdin-mobile-sdk-ios: Copyright (c) Crowdin
CYLTabBarController: Copyright (c) 2026 CYLTabBarController(https://github.com/ChenYilong/CYLTabBarController), L.L.C. All rights reserved.
FSPagerView: Copyright (c) 2017 FSPagerView (https://github.com/WenchaoD/FSPagerView)
FWPopupView: Copyright (c) [2018年] [夏福根]
HXPhotoPicker: Copyright (c) 2017 LoveZYForever
ISEmojiView: Copyright (c) 2015 isaced
KTVHTTPCache: Copyright (c) 2017 Single
LEEAlert: Copyright (c) 2019 LEE
MJRefresh: Copyright (c) 2013-2015 MJRefresh (https://github.com/CoderMJLee/MJRefresh)
Moya: Copyright (c) 2014-present Artsy, Ash Furrow
NXNavigationExtension: Copyright (c) 2020-2021 Leo Lee NXNavigationExtension (https://github.com/l1Dan/NXNavigationExtension)
PhotoBrowser: Copyright (c) 2017-2019 LiangJiongXing <liangjiongxing@qq.com>
Reachability.swift: Copyright (c) 2016 Ashley Mills
ReactiveSwift: Copyright (c) 2012 - 2016, GitHub, Inc.
RxSwift: Copyright © 2015 Shai Mishali, Krunoslav Zaher
SCIndexView: Copyright (c) 2017 TalkingJourney <https://github.com/TalkingJourney>
SDWebImage: Copyright (c) 2009-2020 Olivier Poitrey rs@dailymotion.com
SDWebImageWebPCoder: Copyright (c) 2018 Bogdan Poplauschi
secp256k1.swift: Copyright (c) 2020 GigaBitcoin LLC
SheetViewController: Copyright (c) 2019 antonyereshchenko@gmail.com
SnapKit: Copyright (c) 2011-Present SnapKit Team - https://github.com/SnapKit
SwiftLintPlugins: Copyright (c) 2020 Realm Inc.
SwiftLintPlugins: Copyright (c) 2024 Danny Mösch
TOCropViewController: Copyright (c) 2015-2025 Tim Oliver
UITextView-Placeholder: Copyright (c) 2014 Suyeol Jeon (http://xoul.kr)
YYText: Copyright (c) 2015 ibireme <ibireme@gmail.com>
GoogleUtilities (MIT-licensed component): Copyright (c) 2017 Landon J. Fuller <landon@landonf.org>
```

Each of these license files contains the following text after its copyright
line:

```text
Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in
all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN
THE SOFTWARE.
```

### BSD 3-Clause License

| Package | Repository | Version | Revision | License file | Notes |
| --- | --- | --- | --- | --- | --- |
| CocoaLumberjack | https://github.com/CocoaLumberjack/CocoaLumberjack.git | 3.9.1 | `c5f2ed4d2198` | [LICENSE](https://github.com/CocoaLumberjack/CocoaLumberjack/blob/c5f2ed4d219866117e135cf648180dc7b66739d3/LICENSE) |  |
| leveldb | https://github.com/firebase/leveldb.git | 1.22.5 | `a0bc79961d7b` | [LICENSE](https://github.com/firebase/leveldb/blob/a0bc79961d7be727d258d33d5a6b2f1023270ba1/LICENSE) |  |
| libwebp-Xcode | https://github.com/SDWebImage/libwebp-Xcode.git | 1.6.0 | `2b5256c29ff4` | [LICENSE](https://github.com/SDWebImage/libwebp-Xcode/blob/2b5256c29ff4e20f2a0d5ee863b62b1a22144434/LICENSE) |  |
| sqlcipher | https://github.com/Tencent/sqlcipher | 1.4.7 | `5d8825c22fee` | [LICENSE](https://github.com/Tencent/sqlcipher/blob/5d8825c22feedb421ad6f9ecfc1399460e10d299/LICENSE) |  |
| MMKV | https://github.com/Tencent/MMKV.git | 2.4.0 | `23d652c17e8c` | [LICENSE.TXT](https://github.com/Tencent/MMKV/blob/23d652c17e8c2023bb50f1c92e862a2304eaa2a2/LICENSE.TXT) | BSD 3-Clause for the package itself; bundles components under other licenses, see [Tencent MMKV and WCDB](#tencent-mmkv-and-wcdb) |
| wcdb | https://github.com/Tencent/wcdb | 2.1.16 | `df808591b9f9` | [LICENSE](https://github.com/Tencent/wcdb/blob/df808591b9f9a9ab42156006819c3550d5af13a3/LICENSE) | BSD 3-Clause for the package itself; bundles components under other licenses, see [Tencent MMKV and WCDB](#tencent-mmkv-and-wcdb) |

The BSD 3-Clause license requires its full text, including the copyright line,
to be reproduced. Each package's text is reproduced below as it appears in its
license file at the pinned revision.

#### CocoaLumberjack

```text
BSD 3-Clause License

Copyright (c) 2010-2026, Deusty, LLC
All rights reserved.

Redistribution and use in source and binary forms, with or without modification, are permitted provided that the following conditions are met:

1. Redistributions of source code must retain the above copyright notice, this list of conditions and the following disclaimer.

2. Redistributions in binary form must reproduce the above copyright notice, this list of conditions and the following disclaimer in the documentation and/or other materials provided with the distribution.

3. Neither the name of Deusty nor the names of its contributors may be used to endorse or promote products derived from this software without specific prior written permission of Deusty, LLC.

THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS" AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE ARE DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT HOLDER OR CONTRIBUTORS BE LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE OF THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
```

#### leveldb

```text
Copyright (c) 2011 The LevelDB Authors. All rights reserved.

Redistribution and use in source and binary forms, with or without
modification, are permitted provided that the following conditions are
met:

   * Redistributions of source code must retain the above copyright
notice, this list of conditions and the following disclaimer.
   * Redistributions in binary form must reproduce the above
copyright notice, this list of conditions and the following disclaimer
in the documentation and/or other materials provided with the
distribution.
   * Neither the name of Google Inc. nor the names of its
contributors may be used to endorse or promote products derived from
this software without specific prior written permission.

THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS
"AS IS" AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT
LIMITED TO, THE IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR
A PARTICULAR PURPOSE ARE DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT
OWNER OR CONTRIBUTORS BE LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL,
SPECIAL, EXEMPLARY, OR CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT
LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES; LOSS OF USE,
DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER CAUSED AND ON ANY
THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT
(INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE
OF THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
```

#### libwebp-Xcode

```text
Copyright (c) 2010, Google Inc. All rights reserved.

Redistribution and use in source and binary forms, with or without
modification, are permitted provided that the following conditions are
met:

  * Redistributions of source code must retain the above copyright
    notice, this list of conditions and the following disclaimer.

  * Redistributions in binary form must reproduce the above copyright
    notice, this list of conditions and the following disclaimer in
    the documentation and/or other materials provided with the
    distribution.

  * Neither the name of Google nor the names of its contributors may
    be used to endorse or promote products derived from this software
    without specific prior written permission.

THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS
"AS IS" AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT
LIMITED TO, THE IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR
A PARTICULAR PURPOSE ARE DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT
HOLDER OR CONTRIBUTORS BE LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL,
SPECIAL, EXEMPLARY, OR CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT
LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES; LOSS OF USE,
DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER CAUSED AND ON ANY
THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT
(INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE
OF THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
```

#### sqlcipher

```text
Copyright (c) 2008, ZETETIC LLC
All rights reserved.

Redistribution and use in source and binary forms, with or without
modification, are permitted provided that the following conditions are met:
    * Redistributions of source code must retain the above copyright
      notice, this list of conditions and the following disclaimer.
    * Redistributions in binary form must reproduce the above copyright
      notice, this list of conditions and the following disclaimer in the
      documentation and/or other materials provided with the distribution.
    * Neither the name of the ZETETIC LLC nor the
      names of its contributors may be used to endorse or promote products
      derived from this software without specific prior written permission.

THIS SOFTWARE IS PROVIDED BY ZETETIC LLC ''AS IS'' AND ANY
EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE IMPLIED
WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE ARE
DISCLAIMED. IN NO EVENT SHALL ZETETIC LLC BE LIABLE FOR ANY
DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL DAMAGES
(INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES;
LOSS OF USE, DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER CAUSED AND
ON ANY THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT
(INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE OF THIS
SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
```

#### Tencent MMKV and WCDB

MMKV and WCDB ship a combined license file that covers the package itself
(BSD 3-Clause) and the third-party components bundled in its source. The full
terms of every component are in the linked license files. Copyright lines as
listed in those files:

```text
MMKV: Copyright (C) 2018 THL A29 Limited, a Tencent company.  All rights reserved.
MMKV: Copyright (c) 1998-2018 The OpenSSL Project.
MMKV: Copyright (C) 1995-1998 Eric Young (eay@cryptsoft.com)
MMKV: Copyright (c) 1998-2018 The OpenSSL Project.  All rights reserved.
MMKV: Copyright (C) 2014 seven456@gmail.com
MMKV: Copyright (C) 1995-2017 Jean-loup Gailly and Mark Adler
MMKV: Copyright (c) 2016 Wenzel Jakob <wenzel.jakob@epfl.ch>, All rights reserved.
wcdb: Copyright (C) 2017 THL A29 Limited, a Tencent company.  All rights reserved.
wcdb: Copyright (C) 2006-2011 The Android Open Source Project
wcdb: Copyright (c) 1998-2016 The OpenSSL Project.
wcdb: Copyright (C) 1995-1998 Eric Young (eay@cryptsoft.com)
wcdb: Copyright (c) 1998-2016 The OpenSSL Project.  All rights reserved.
wcdb: Copyright (c) 1995-2012 International Business Machines Corporation and others
wcdb: Copyright (c) 2008, ZETETIC LLC
```

Components listed in those files:

- MMKV: OpenSSL 1.1.0i (OpenSSL License and original SSLeay License),
  MultiprocessSharedPreferences v1.0 (Apache License 2.0), zlib v1.2.11
  (zlib License), pybind11 v2.5.0 (BSD 3-Clause).
- WCDB: Android Source Code 4.3 (Apache License 2.0), SQLite 3.11.0 (public
  domain), OpenSSL 1.0.2j (OpenSSL License and original SSLeay License),
  ICU4C 50.1 (ICU License), SQLCipher 3.4.0 (BSD 3-Clause).

Acknowledgments required by the OpenSSL and SSLeay licenses quoted in those
files:

```text
This product includes software developed by the OpenSSL Project for use in the OpenSSL Toolkit. (http://www.openssl.org/)
This product includes cryptographic software written by Eric Young (eay@cryptsoft.com)
```

BSD 3-Clause license text as given in the MMKV license file (the copyright
holders are those listed above):

```text
Redistribution and use in source and binary forms, with or without modification, are permitted provided that the following conditions are met:

Redistributions of source code must retain the above copyright notice, this list of conditions and the following disclaimer.
Redistributions in binary form must reproduce the above copyright notice, this list of conditions and the following disclaimer in the documentation and/or other materials provided with the distribution.
Neither the name of [copyright holder] nor the names of its contributors may be used to endorse or promote products derived from this software without specific prior written permission.

THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS" AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE ARE DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT HOLDER OR CONTRIBUTORS BE LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE OF THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
```

### Apache License 2.0

| Package | Repository | Version | Revision | License file | Notes |
| --- | --- | --- | --- | --- | --- |
| abseil-cpp-binary | https://github.com/google/abseil-cpp-binary.git | 1.2024072200.0 | `bbe8b69694d7` | [LICENSE](https://github.com/google/abseil-cpp-binary/blob/bbe8b69694d7873315fd3a4ad41efe043e1c07c5/LICENSE) |  |
| app-check | https://github.com/google/app-check.git | 11.3.1 | `3e33dd27dd4c` | [LICENSE](https://github.com/google/app-check/blob/3e33dd27dd4c69bd81c7c81fe61d8ccf58846902/LICENSE) |  |
| firebase-ios-sdk | https://github.com/firebase/firebase-ios-sdk.git | 12.18.0 | `346daa9f4631` | [LICENSE](https://github.com/firebase/firebase-ios-sdk/blob/346daa9f46316aa372b35b317e18224acc2e9063/LICENSE) |  |
| google-ads-on-device-conversion-ios-sdk | https://github.com/googleads/google-ads-on-device-conversion-ios-sdk | 3.6.1 | `dc39082d8881` | [LICENSE](https://github.com/googleads/google-ads-on-device-conversion-ios-sdk/blob/dc39082d8881109d35b94b1c122164c0e8d08a55/LICENSE) | Resolved only, not linked (declared by firebase-ios-sdk; the app links only FirebaseCore and FirebaseMessaging) |
| GoogleAppMeasurement | https://github.com/google/GoogleAppMeasurement.git | 12.18.0 | `f04760d46029` | [LICENSE](https://github.com/google/GoogleAppMeasurement/blob/f04760d460296cc0fa430935a7be212e5bd67fc5/LICENSE) | Resolved only, not linked (declared by firebase-ios-sdk; the app links only FirebaseCore and FirebaseMessaging) |
| GoogleDataTransport | https://github.com/google/GoogleDataTransport.git | 10.1.1 | `ba3358d3c3db` | [LICENSE](https://github.com/google/GoogleDataTransport/blob/ba3358d3c3dbae8ef230b58a46b97ad65e84e974/LICENSE) |  |
| GoogleUtilities | https://github.com/google/GoogleUtilities.git | 8.1.2 | `9f183ae842be` | [LICENSE](https://github.com/google/GoogleUtilities/blob/9f183ae842be978784f2963a343682e0c46d8fb3/LICENSE) | License file also contains an MIT-licensed component (see MIT section) |
| grpc-binary | https://github.com/google/grpc-binary.git | 1.69.1 | `75b31c842f66` | [LICENSE](https://github.com/google/grpc-binary/blob/75b31c842f664a0f46a2e590a570e370249fd8f6/LICENSE) |  |
| gtm-session-fetcher | https://github.com/google/gtm-session-fetcher.git | 5.3.1 | `724a52eea632` | [LICENSE](https://github.com/google/gtm-session-fetcher/blob/724a52eea6329b7e12d3ad8300d76ca9f3895fcc/LICENSE) |  |
| interop-ios-for-google-sdks | https://github.com/google/interop-ios-for-google-sdks.git | 101.0.0 | `040d087ac226` | [LICENSE](https://github.com/google/interop-ios-for-google-sdks/blob/040d087ac2267d2ddd4cca36c757d1c6a05fdbfe/LICENSE) |  |
| Kronos | https://github.com/MobileNativeFoundation/Kronos.git | 4.3.0 | `1b2d25bb6aad` | [LICENSE](https://github.com/MobileNativeFoundation/Kronos/blob/1b2d25bb6aad7052559035906f9fd01bb71fe6ba/LICENSE) |  |
| lottie-ios | https://github.com/airbnb/lottie-ios.git | 4.6.1 | `f4db77d7feac` | [LICENSE](https://github.com/airbnb/lottie-ios/blob/f4db77d7feacba0c2360b84a40c38a6ce8ff399d/LICENSE) |  |
| promises | https://github.com/google/promises.git | 2.4.1 | `f4a19a3c313d` | [LICENSE](https://github.com/google/promises/blob/f4a19a3c313dc2616c70bb49d29a799fb16be837/LICENSE) |  |
| swift-collections | https://github.com/apple/swift-collections.git | 1.2.1 | `8c0c0a8b49e0` | [LICENSE.txt](https://github.com/apple/swift-collections/blob/8c0c0a8b49e080e54e5e328cc552821ff07cd341/LICENSE.txt) | Apache 2.0 with the Swift Runtime Library Exception |
| swift-log | https://github.com/apple/swift-log | 1.12.0 | `5073617dac96` | [LICENSE.txt](https://github.com/apple/swift-log/blob/5073617dac96330a486245e4c0179cb0a6fd2256/LICENSE.txt) | Has a [NOTICE.txt](https://github.com/apple/swift-log/blob/5073617dac96330a486245e4c0179cb0a6fd2256/NOTICE.txt); reproduced below |
| swift-protobuf | https://github.com/apple/swift-protobuf.git | 1.38.1 | `55d7a1cc5666` | [LICENSE.txt](https://github.com/apple/swift-protobuf/blob/55d7a1cc5666b85c13464aea1c4b4a90feccb4c8/LICENSE.txt) | Apache 2.0 with the Swift Runtime Library Exception |

The full license text is at https://www.apache.org/licenses/LICENSE-2.0 and in
each package's license file. Except for Lottie, the license files contain only
the Apache 2.0 text with the template line `Copyright [yyyy] [name of copyright
owner]` and no project-specific copyright line. Copyright lines present:

```text
lottie-ios: Copyright 2018 Airbnb, Inc.
```

NOTICE file of swift-log (Apache 2.0 section 4(d)):

```text
The SwiftLog Project
                            ========================

Please visit the SwiftLog web site for more information:

  * https://github.com/apple/swift-log

Copyright 2018, 2019 The SwiftLog Project

The SwiftLog Project licenses this file to you under the Apache License,
version 2.0 (the "License"); you may not use this file except in compliance
with the License. You may obtain a copy of the License at:

  https://www.apache.org/licenses/LICENSE-2.0

Unless required by applicable law or agreed to in writing, software
distributed under the License is distributed on an "AS IS" BASIS, WITHOUT
WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied. See the
License for the specific language governing permissions and limitations
under the License.

Also, please refer to each LICENSE.<component>.txt file, which is located in
the 'license' directory of the distribution file, for the license terms of the
components that this product depends on.

-------------------------------------------------------------------------------

This product contains a derivation of the lock implementation and various
scripts from SwiftNIO.

  * LICENSE (Apache License 2.0):
    * https://www.apache.org/licenses/LICENSE-2.0
  * HOMEPAGE:
    * https://github.com/apple/swift-nio
```

### zlib License

| Package | Repository | Version | Revision | License file | Notes |
| --- | --- | --- | --- | --- | --- |
| nanopb | https://github.com/firebase/nanopb.git | 2.30910.0 | `b7e1104502ec` | [LICENSE.txt](https://github.com/firebase/nanopb/blob/b7e1104502eca3a213b46303391ca4d3bc8ddec1/LICENSE.txt) |  |
| CryptoSwift | https://github.com/krzyzanowskim/CryptoSwift.git | 1.9.0 | `e45a26384239` | [LICENSE](https://github.com/krzyzanowskim/CryptoSwift/blob/e45a26384239e028ec87fbcc788f513b67e10d8f/LICENSE) | zlib-style license with an additional acknowledgment clause |

#### nanopb

```text
Copyright (c) 2011 Petteri Aimonen <jpa at nanopb.mail.kapsi.fi>

This software is provided 'as-is', without any express or
implied warranty. In no event will the authors be held liable
for any damages arising from the use of this software.

Permission is granted to anyone to use this software for any
purpose, including commercial applications, and to alter it and
redistribute it freely, subject to the following restrictions:

1. The origin of this software must not be misrepresented; you
   must not claim that you wrote the original software. If you use
   this software in a product, an acknowledgment in the product
   documentation would be appreciated but is not required.

2. Altered source versions must be plainly marked as such, and
   must not be misrepresented as being the original software.

3. This notice may not be removed or altered from any source
   distribution.
```

#### CryptoSwift

```text
Copyright (C) 2014-3099 Marcin Krzyżanowski <marcin.krzyzanowski@gmail.com>
This software is provided 'as-is', without any express or implied warranty.

In no event will the authors be held liable for any damages arising from the use of this software.

Permission is granted to anyone to use this software for any purpose,including commercial applications, and to alter it and redistribute it freely, subject to the following restrictions:

- The origin of this software must not be misrepresented; you must not claim that you wrote the original software. If you use this software in a product, an acknowledgment in the product documentation is required.
- Altered source versions must be plainly marked as such, and must not be misrepresented as being the original software.
- This notice may not be removed or altered from any source or binary distribution.
- Redistributions of any form whatsoever must retain the following acknowledgment: 'This product includes software developed by the "Marcin Krzyzanowski" (http://krzyzanowskim.com/).'
```

As required by the CryptoSwift license: This product includes software
developed by the "Marcin Krzyzanowski" (http://krzyzanowskim.com/).

### Mozilla Public License 2.0

| Package | Repository | Version | Revision | License file | Notes |
| --- | --- | --- | --- | --- | --- |
| logger-ios | https://github.com/planetary-social/logger-ios | 1.1.0 | `d25fb7d95d76` | [LICENSE](https://github.com/planetary-social/logger-ios/blob/d25fb7d95d76953b8bbbc2ce167b26914bc5264b/LICENSE) | Resolved from the upstream repository; source is available at the linked revision |

The license file contains only the MPL 2.0 text and no copyright line. The full
license text is at https://mozilla.org/MPL/2.0/.

### Stream Video SDK

| Package | Repository | Version | Revision | License file | Notes |
| --- | --- | --- | --- | --- | --- |
| stream-core-swift | https://github.com/GetStream/stream-core-swift.git | 0.11.0 | `9bb868268e4a` | [LICENSE](https://github.com/GetStream/stream-core-swift/blob/9bb868268e4a4379508e197197610c3dfda47af2/LICENSE) |  |
| stream-video-swift | https://github.com/GetStream/stream-video-swift.git | 1.55.0 | `83f215d4c687` | [LICENSE](https://github.com/GetStream/stream-video-swift/blob/83f215d4c687525746746d01bab37aac4841c618/LICENSE) |  |
| stream-video-swift-webrtc | https://github.com/GetStream/stream-video-swift-webrtc.git | 145.25.0 | `b794b7c9b44b` | [LICENSE](https://github.com/GetStream/stream-video-swift-webrtc/blob/b794b7c9b44b3dfedc2b122e904b1ddb4cca6a25/LICENSE) |  |

These packages are distributed under Stream.io, Inc.'s Source Code License
Agreement (a proprietary license), as stated in each license file; their
license files contain no separate copyright line. Linking with them is
covered by the additional permission in [LICENSE-EXCEPTION](LICENSE-EXCEPTION).
