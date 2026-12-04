# 앱 스토어 배포 안내 — JEJU MOMENT (Flutter `app/`)

구글 플레이 · 앱 스토어에 올릴 때 필요한 것을 정리했습니다. 비용 · 정책은 **2026-12-04 에 웹에서 확인한 값**이며 자주 바뀝니다. 올리기 전에 아래 출처를 다시 보세요.

> 계정 만들기 · 결제 · 신원 확인 · 서명 키 만들기 · 앱 아이디 정하기는 **본인이 직접** 합니다. 이 문서는 순서만 안내합니다.
> 서명 키(`.jks`)와 비밀번호는 git 에 올리지 않습니다(AGENTS.md 비밀 값 규칙).

## 목차

1. [한눈에 비교](#1-한눈에-비교)
2. [이 프로젝트에서 먼저 고칠 것](#2-이-프로젝트에서-먼저-고칠-것)
3. [구글 플레이 순서](#3-구글-플레이-순서)
4. [앱 스토어(iOS) 순서](#4-앱-스토어ios-순서)
5. [스토어에 적을 개인정보 내용](#5-스토어에-적을-개인정보-내용)
6. [출처](#6-출처)

## 1. 한눈에 비교

| | 구글 플레이 | 앱 스토어 |
|---|---|---|
| 가입 | Google Play Console 개발자 계정(개인 · 조직) | Apple Developer Program(개인 · 조직), 이중 인증을 켠 Apple 계정 |
| 등록 비용 | **25달러, 한 번만** (해마다 내지 않음) | **99달러 / 1년** (나라별 현지 통화 가격, 해마다 갱신) |
| 신원 확인 | 개발자 신원 확인 필수(2026-09-30 부터 일부 나라에서 확인된 개발자 앱만 설치, 2027 전 세계로 확대) | 법적 이름 · 연락처 확인, 조직은 D-U-N-S 번호 · 공개 웹사이트 필요 |
| 처음 공개 전 조건 | **2023-11-13 이후 만든 개인 계정은 비공개 테스트 12명 이상 · 14일 연속** 뒤 프로덕션 신청 | 심사(App Review) 통과 |
| 올리는 파일 | Android App Bundle(`.aab`) | Xcode 로 만든 아카이브(`.ipa`) — **Mac · Xcode 필요** |
| 기술 조건 | 새 앱 · 업데이트는 **Android 16(API 36) 이상을 대상**(2026-08-31 부터) | **Xcode 26 이상 · iOS 26 SDK** 로 빌드(2026년 4월부터) |
| 개인정보 | 처리방침 URL + 「데이터 보안(Data safety)」 양식 필수 | 처리방침 URL + 「앱 개인정보(App Privacy)」 항목 필수 |

## 2. 이 프로젝트에서 먼저 고칠 것

지금 `app/` 상태(2026-12-04)에서 스토어에 올리기 전에 손볼 곳입니다. 아직 고치지 않았습니다.

| 무엇 | 지금 | 해야 할 일 |
|---|---|---|
| 앱 아이디 | `com.goldmagnet.jeju_hanbakwi` (`android/app/build.gradle.kts`) | 한 번 올리면 못 바꿉니다. 내 도메인 · 이름으로 정하고, 바꾸면 Supabase Redirect URLs 와 `AndroidManifest.xml` 의 로그인 돌아오는 주소도 함께 |
| 앱 이름 | `android:label="jeju_hanbakwi"` | `JEJU MOMENT` 처럼 보여 줄 이름으로 |
| 서명 | release 가 debug 키로 서명됨 | 업로드 키를 만들고 `key.properties`(git 제외)로 release 서명 설정 |
| 버전 | `pubspec.yaml` 의 `version: 1.0.0+1` | 올릴 때마다 `+` 뒤 숫자(versionCode)를 올림 |
| 대상 API | `flutter.targetSdkVersion` | Flutter 를 최신으로 두고, 빌드 결과가 API 36 이상인지 확인 |
| 서버 주소 | `env.json` 의 `API_URL` 이 로컬(`10.0.2.2`) | 배포 서버 `https://jeju-hanbakwi-api-three.vercel.app` 로 빌드 |
| iOS 폴더 | `app/ios/` 가 없음 | Mac 에서 `flutter create --platforms=ios .` 로 만든 뒤 설정 |
| 처리방침 URL | 웹 `/privacy` 가 있음 | 스토어에 `https://jeju-hanbakwi-ten.vercel.app/privacy` 를 적음(담당 연락처 칸을 채운 뒤) |

## 3. 구글 플레이 순서

1. **개발자 계정 만들기** — <https://play.google.com/console> 에서 가입, 25달러 결제, 신원 확인. (본인이 직접)
2. **업로드 키 만들기** — PowerShell 에서(경로 · 별칭은 원하는 대로, 비밀번호는 직접 입력):
   ```powershell
   keytool -genkey -v -keystore $env:USERPROFILE\upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```
   `keytool` 은 Android Studio 에 들어 있는 JDK 의 `bin` 폴더에 있습니다. 키 파일은 **저장소 밖**에 두고 따로 백업합니다.
3. **release 서명 설정** — `app/android/key.properties`(git 에 올리지 않음)에 키 경로 · 별칭 · 비밀번호를 적고, `build.gradle.kts` 의 release 가 그 키를 쓰게 합니다. 방법은 Flutter 공식 문서 「Build and release an Android app」의 *Configure signing in gradle* 절을 따릅니다.
4. **번들 만들기**:
   ```powershell
   cd app
   flutter build appbundle --release --dart-define=API_URL=https://jeju-hanbakwi-api-three.vercel.app --dart-define=SUPABASE_URL=<Supabase 주소> --dart-define=SUPABASE_ANON_KEY=<공개 키>
   ```
   결과: `app\build\app\outputs\bundle\release\app-release.aab`
5. **앱 만들기 · 스토어 정보** — Play Console 에서 앱 이름, 짧은 설명, 아이콘(512×512), 그래픽 이미지(1024×500), 휴대폰 스크린샷, 카테고리(여행 및 지역정보), 연락처 이메일, 처리방침 URL.
6. **앱 콘텐츠 설문** — 데이터 보안(5절 참고), 콘텐츠 등급, 대상 연령, 광고 여부(없음).
7. **비공개 테스트** — 테스트 트랙에 `.aab` 를 올리고 테스터 **12명 이상을 14일 연속** 유지(개인 계정). 그 뒤 「프로덕션 액세스 신청」.
8. **프로덕션 출시** — 심사가 끝나면 공개됩니다.

## 4. 앱 스토어(iOS) 순서

**Mac 과 Xcode 가 꼭 필요합니다.** Windows 에서는 iOS 빌드 · 업로드를 할 수 없습니다.

1. **Apple Developer Program 가입** — <https://developer.apple.com/programs/enroll/> (99달러/년, 이중 인증 Apple 계정). (본인이 직접)
2. **iOS 폴더 만들기** — Mac 에서 `cd app; flutter create --platforms=ios .`
3. **번들 ID · 서명** — Xcode 에서 `ios/Runner.xcworkspace` 를 열고 Signing & Capabilities 에서 팀 · 번들 ID 지정(자동 서명 권장). 로그인 돌아오는 주소(URL Scheme)를 `Info.plist` 에 추가하고 Supabase Redirect URLs 에도 등록.
4. **App Store Connect 에 앱 만들기** — <https://appstoreconnect.apple.com> 에서 이름 · 번들 ID · 처리방침 URL · 앱 개인정보 항목 · 스크린샷.
5. **빌드 · 올리기**:
   ```bash
   flutter build ipa --release --dart-define=API_URL=https://jeju-hanbakwi-api-three.vercel.app ...
   ```
   만들어진 아카이브를 Xcode Organizer 나 Transporter 앱으로 올립니다(Xcode 26 이상).
6. **TestFlight** 로 먼저 확인 → **심사 제출** → 통과하면 출시.

## 5. 스토어에 적을 개인정보 내용

[개인정보 처리방침](../web/src/lib/brand.ts)(`PRIVACY_TEXT`, 웹 `/privacy`)과 같게 적습니다.

| 항목 | 값 |
|---|---|
| 수집하는 데이터 | 이메일 주소, 이름, 사용자 ID(구글 계정 고유번호), 프로필 사진 / 앱 활동(도움말 AI 사용 횟수) |
| 목적 | 계정 관리(로그인), 앱 기능(AI 하루 무료 횟수) |
| 제3자 공유 | 없음(Supabase · Google · Vercel 은 처리 위탁) |
| 전송 암호화 | 예(HTTPS) |
| 삭제 요청 | 가능(처리방침의 연락처) — 플레이는 계정 삭제 요청 방법(URL)을 따로 요구하므로 안내 페이지가 필요 |
| 위치 | 「내 위치」 기능을 쓰면 기기 안에서만 쓰고 서버로 보내지 않는지 코드로 다시 확인한 뒤 적기 |

## 6. 출처

확인 날짜: 2026-12-04

- Google Play 개인 계정 테스트 요건(12명 · 14일): <https://support.google.com/googleplay/android-developer/answer/14151465>
- Google Play 대상 API 수준(API 36, 2026-08-31): <https://support.google.com/googleplay/android-developer/answer/11926878> · <https://developer.android.com/google/play/requirements/target-sdk>
- Android 개발자 신원 확인 일정: <https://support.google.com/android-developer-console/answer/16561738> · <https://android-developers.googleblog.com/2026/03/android-developer-verification-rolling-out-to-all-developers.html>
- 데이터 보안 양식 · 처리방침: <https://support.google.com/googleplay/android-developer/answer/10787469>
- Google Play 등록비(25달러, 한 번): <https://support.google.com/googleplay/android-developer/answer/6112435>
- Apple Developer Program 가입 · 비용(99달러/년): <https://developer.apple.com/programs/enroll/> · <https://developer.apple.com/support/enrollment/>
- App Store 업로드 SDK 조건(Xcode 26 · iOS 26 SDK): <https://developer.apple.com/news/upcoming-requirements/>
- Flutter 배포 문서: <https://docs.flutter.dev/deployment/android> · <https://docs.flutter.dev/deployment/ios>
