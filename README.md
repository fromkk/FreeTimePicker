#  Free time picker iOS application.

This is iOS application for search free time in your calendar.

![ogb](images/ogp.png)

[![Build Status](https://app.bitrise.io/app/1e5ee18b31a8c2b1/status.svg?token=A0DCFVC9_LGYtl_d7QhUgQ&branch=main)](https://app.bitrise.io/app/1e5ee18b31a8c2b1)

Search | Detail
-------|--------
![search](images/search.png) | ![detail](images/detail.png)

## Environment

- Xcode Version 27.3 (27C47)
- iOS 18.0 or later

Dependencies (Firebase Analytics, Google Mobile Ads) are managed with Swift Package Manager. Open `FreeTimePicker.xcworkspace` and Xcode resolves them automatically.

## Ready

### Firebase

```sh
cp $YOUR_GOOGLE_SERVICE_INFO_PLIST FreeTimePicker/Resources/GoogleService-Info.plist
```

### AdMob

```sh
cp FreeTimePicker/Config/Config-Debug.xcconfig.sample FreeTimePicker/Config/Config-Debug.xcconfig
cp FreeTimePicker/Config/Config-Release.xcconfig.sample FreeTimePicker/Config/Config-Release.xcconfig
```

and replace `[YOUR_ADMOB_APP_ID]` to your AdMob App ID and replace `[YOUR_ADMOB_UNIT_ID]` to your AdMob unit ID in xcconfig.

## Using

EventKit, SwiftUI, WidgetKit, Combine, Intents Extension
