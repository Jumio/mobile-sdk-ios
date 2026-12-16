![Header Graphic](images/jumio_feature_graphic.jpg)

# Integration Guide for iOS SDK

Jumio’s products allow businesses to establish the genuine identity of their users by verifying government-issued IDs in real-time. ID Verification, Selfie Verification and other services are used by financial service organizations and other leading brands to create trust for safe onboarding, money transfers and user authentication.

## Table of Contents
- [Release Notes](#release-notes)
- [Code Documentation](#code-documentation)
- [Setup](#setup)
  - [Dependencies](#dependencies)
    - [Via Swift Package Manager](#via-swift-package-manager)
    - [Via Carthage](#via-carthage)
    - [Manually](#manually)
  - [SDK Version Check](#sdk-version-check)
  - [Jailbreak Detection](#jailbreak-detection)
  - [Build Settings](#build-settings)
  - [NFC Setup](#nfc-setup)
  - [Digital Identity Setup](#digital-identity-setup)
  - [Risk Signal: Device Risk](#risk-signal-device-risk)
- [ML Models](#ml-models)
  - [Bundling models in the app](#bundling-models-in-the-app)
  - [Preloading models](#preloading-models)
- [Initialization](#initialization)
- [Configuration](#configuration)
  - [Workflow Selection](#workflow-selection)
  - [Transaction Identifiers](#transaction-identifiers)
  - [Preselection](#preselection)
  - [Camera Handling](#camera-handling)
- [SDK Workflow](#sdk-workflow)
  - [Initialization](#initialization)
  - [Success](#success)
  - [Error](#error)
  - [Retrieving information](#retrieving-information)
- [Default UI](#default-ui)
- [Custom UI](#custom-ui)
  - [Controller Handling](#controller-handling)
  - [Location Handling](#location-handling)
  - [Credential Handling](#credential-handling)
  - [ScanPart Handling](#scanpart-handling)
  - [Result and Error Handling](#result-and-error-handling)
- [Customization](#customization)
  - [Customization Tool](#customization-tool)
  - [Default UI customization](#default-ui-customization)
  - [Custom UI customization](#custom-ui-customization)
- [Security](#security)
- [Support](#support)

## Release Notes

Please refer to our [Change Log](changelog.md) for more information. Current SDK version: **4.20.0**

For technical changes that should be considered when updating the SDK, please read our [Transition Guide](transition_guide.md).

## Code Documentation

Full API documentation for the Jumio iOS SDK can be found [here](https://jumio.github.io/mobile-sdk-ios/Jumio).

## Setup

The [basic setup](../README.md#basics) is required before continuing with the following setup for the Jumio SDK. If you are updating your SDK to a newer version, please also refer to:

:arrow_right:&nbsp;&nbsp;[Changelog](changelog.md)  
:arrow_right:&nbsp;&nbsp;[Transition Guide](transition_guide.md)

### Dependencies

⚠️&nbsp;__Note:__ The CocoaPods trunk has been made read-only by its maintainers, so new SDK versions can no longer be published to CocoaPods. The last version available via CocoaPods is **4.19.0**; existing releases remain available there.

#### Via Swift Package Manager

Jumio supports Swift Package Manager for easy integration of the SDK for version **4.4.0 and above**.

To integrate the Jumio SDK with Swift Package Manager, add this [repo](https://github.com/Jumio/mobile-sdk-ios.git) as a dependency to your project.

The Jumio SDK contains five different targets. Add them to your project based on the functionality that you need in your application.

```

#Core (always add):
Jumio # Manual & DocFinder Capture

#Addons:
JumioLiveness # Jumio liveness functionality
JumioDefaultUI # Default UI functionality
JumioNFC # NFC functionality
JumioLocalization # Adds strings for localization

```

#### Via Carthage

Starting from SDK 4.5.0 Jumio supports Carthage as dependency management tool for easy integration of the SDK.

Adapt you Cartfile and add Jumio dependencies. Check the following example how a Cartfile could look like:

```

#Core (always add):
binary "https://raw.githubusercontent.com/Jumio/mobile-sdk-ios/master/Carthage/Jumio.json" == 4.20.0

#Addons:
binary "https://raw.githubusercontent.com/Jumio/mobile-sdk-ios/master/Carthage/JumioLiveness.json" == 4.20.0
binary "https://raw.githubusercontent.com/Jumio/mobile-sdk-ios/master/Carthage/JumioDefaultUI.json" == 4.20.0
binary "https://raw.githubusercontent.com/Jumio/mobile-sdk-ios/master/Carthage/JumioNFC.json" == 4.20.0

```

Update you Carthage dependencies via Terminal:

```

carthage update --use-xcframeworks

```

### Manually

Download our frameworks manually via [ios-jumio-mobile-sdk-4.20.0.zip](https://repo.mobile.jumio.ai/com/jumio/ios/jumio-mobile-sdk/4.20.0/ios-jumio-mobile-sdk-4.20.0.zip).

⚠️&nbsp;__Note:__ Our sample project on GitHub contains the sample implementation without our frameworks. The project file contains a “Run Script Phase” which downloads our frameworks automatically during build time.

The Jumio Mobile SDK consists of several dynamic frameworks. Depending on which product you use, you'll have to add the right frameworks to your project.

Please see [Strip unused frameworks](integration_faq.md#strip-unused-frameworks) for more information.

Add the following linker flags to your Xcode Build Settings:  

- "-lc++"
- "-ObjC" (recommended) or -all_load

Make sure that the following Xcode build settings in your app are set accordingly:

| Setting                       | Value |
| :---------------------------- | :---: |
| Link Frameworks Automatically |  YES  |

### SDK Version Check

Use [`Jumio.SDK.version`][sdkVersion] to check which SDK version is being used.

### Device & App Integrity
We strongly suggest to run the SDK only on uncompromised devices and in untampered apps. We advise the following checks and settings to further hinder attackers from modifying the SDKs behaviour. 

#### Jailbreak Detection
For security reasons, applications implementing the SDK should not run on jailbroken devices. We strongly advise to add a self-devised check to prevent users from running the SDK on jailbroken devices. We provide the below method [`isJailbroken`][isJailbroken] as a fallback mechanism.
```
Jumio.SDK.isJailbroken
```

⚠️&nbsp;&nbsp;__Note:__ Please be aware that this jailbreak check uses various lightweight mechanisms for detection and doesn't guarantee to detect 100% of all jailbroken devices.

#### Build Settings
For security reasons, you should set the following build settings:
Activate the Enhanced Security capability and check "Enable Additional Runtime Platform Restrictions" and "Enable-Read-only Platform Memory" to leverage the platform's advanced hardening features.
To generate a position independent executable, the build settings "Generate Position-Dependent Executable" and "Generate Position-Dependent Code" should both be set to "No".
For Objective-C projects, you should enable stack canaries by adding "-fstack-protector-all" to "Other C Flags".
For Objective-C projects, you should set "Objective-C Automatic Reference Counting" to "Yes".

#### App Attest
Use App Attest to check whether an attacker modified the binary of your application before installing it. We suggest to sign API token requests with App Attest and to return tokens only to legitimate applications.

#### Deny Debugger Usage
We recommend to deny debugging of publicly released apps. We published a [Guide](https://medium.com/jumio/the-invisible-shield-implementing-low-level-anti-debugging-in-ios-1a70a905c318), which provides detailed instructions on how to prevent attackers from debugging your app.

### NFC Setup

To make our SDK capable of reading NFC chips you will need to set the following settings:

Add the Near Field Communication Tag Reading capability to your project, App ID and provisioning profiles in [Apple Developer portal](https://developer.apple.com).
Add `NFCReaderUsageDescription` to your **info.plist** file with a proper description of why you are using this feature. You will also need to add the following key and value to your plist file to be able to read NFC chips from passports and identity cards:

```

<key>com.apple.developer.nfc.readersession.iso7816.select-identifiers</key>
<array>
<string>A0000002471001</string>
</array>

```

### Digital Identity Setup

Over the course of Digital Identity verification with 'ID by Mastercard' the SDK will launch an according third party application representing your Digital Identity.
Communication between both applications (your integrating application and the Digital Identity application) is done via a so-called "deep link".

#### Deep link setup

To enable your app specific deep link, our support team has to setup an according scheme of your choice for you. This scheme will be used by the SDK to identify your application while returning from the Digital Identity provider's application. For the scheme basically any string can be used, however it is recommended that it is unique to your application in some way.

Following snippet shows how the deep link needs to be setup in your application's `AppDelegate.swift` file:

```swift
func application(_ app: UIApplication, open url: URL, options: [UIApplication.OpenURLOptionsKey : Any]) -> Bool{
    guard Jumio.SDK.handleDeeplinkURL(url) else {
        return false
    }
    return true
}
```

#### Other Digital Identity providers

Other Digital Identity providers, like 'Brazil CNH-e PDF' or 'eIDAS', stay within the app. Follow [Jumio ID Credential](#jumio-id-credential) and implement the [Scan Steps](#scan-steps) needed for the [`Jumio.Scan.Mode`][jumioScanMode] `digital`.

### Risk Signal: Device Risk

If you want to include risk signals into your application, please check our [Risk Signal guide](https://documentation.jumio.ai/docs/references/riskSignals/deviceRiskCheck/deviceRisk).

#### Iovation setup

To integrate the device risk vendor Iovation into your application, please follow the [Iovation integration guide](https://github.com/iovation/deviceprint-SDK-iOS).

#### API call

To provide Jumio with the generated Device Risk blackbox, please follow the [Device Risk API guide](https://documentation.jumio.ai/docs/references/riskSignals/deviceRiskCheck/deviceRiskwithMobileSDK).

---

## ML Models

By default, required models get downloaded by the SDK if not provided via the bundle or preloaded.

### Bundling models in the app

You can download our encrypted models and add them to your bundle for the following frameworks.

⚠️&nbsp;&nbsp;**Note:** Make sure not to alter the downloaded models (name or content) before adding them to your bundle.

#### ID Verification

You can find the models required for the [`Jumio.Scan.Mode`][jumioScanMode] `docFinder` [here](https://cdn.mobile.jumio.ai/ios/model/mobile-classifier-model-1.0.0.enc) and [here](https://cdn.mobile.jumio.ai/ios/model/docfinderModel_121923.enc).

#### Liveness

If you are using JumioLiveness.xcframework, find the required models [here](https://cdn.mobile.jumio.ai/ios/model/liveness_sdk_assets_v_1_1_5.enc).

### Preloading models

In version `4.9.0` we introduced the [`Jumio.Preloader`][jumioPreloader]jumioPreloader. It provides functionality to preload models without the JumioSDK being initialized. To do so call:

```swift
Jumio.Preloader.shared.preloadIfNeeded()
```

The [`Jumio.Preloader`][jumioPreloader] will identify which models are required based on your configuration.

Preloaded models are cached so they will not be downloaded again. To clean the models call:

```swift
Jumio.Preloader.clean()
```

⚠️&nbsp;&nbsp;**Note:** `clean` should never be called while the SDK is running.

To get notified that preloading has finished, you can implement the [`Jumio.Preloader.Delegate`][jumioPreloaderDelegate] methods and set the delegate as follows:

```swift
Jumio.Preloader.shared.delegate = {your delegate}
```

---

## Initialization

Create an OAuth2 Client ID and Client secret pair for your backend in the Jumio Portal under **Settings &gt; Configuration &gt; API credentials &gt; OAuth2 Clients**, with the permission **"Initiate" only**. See [API Credentials](https://documentation.jumio.ai/docs/portals/settings/IDVSettings#api-credentials) for details.

⚠️&nbsp;__Security requirement: keep credentials off the device__
Your Client ID, Client secret, and any legacy API token and API secret must __NEVER__ be embedded in, bundled with, sent, or stored in your mobile app. This includes source code, configuration files, resources, and build settings. Credentials in a published app can be extracted, even if obfuscated. Use them only on your server. The app must only ever receive the SDK transaction token.

### How initialization works

1. Your app requests a new verification session from your backend. Authenticate this request as you would do for any other call to your backend.
2. Your backend uses the Client ID and Client secret to generate an OAuth2 access token.
3. Your backend sends a workflow request using the OAuth2 access token and receives the SDK transaction token. For more details, please refer to Authentication and Encryption.
4. Your backend returns __only the SDK transaction token__ to the app.
5. Your app initializes the Jumio SDK with the SDK transaction token.

```
sdk = Jumio.SDK()
sdk.token = sdkTokenFromYourBackend   // obtained at runtime, NEVER HARDCODED
sdk.dataCenter = jumioDataCenter
```

Make sure that your SDK token is correct. If it isn't, an exception will be thrown. Data center is set to `JumioDataCenter.US` by default. If your customer account is in the EU data center, use `JumioDataCenter.EU` instead. Alternatively, use `JumioDataCenter.SG` for Singapore.

Request the SDK token immediately before starting the SDK, request a new one for each verification, and do not persist it on the device. Make sure initialization and presentation are timely within one minute. On iPads, the presentation style `UIModalPresentationFormSheet` is default and mandatory.

```
self.present(jumioViewController, animated: true, completion: nil)
```

⚠️&nbsp;__Already shipped credentials in an app?__ Treat them as compromised. Rotate them and release an updated app version that retrieves the SDK transaction token from your backend. Contact your Jumio Account Manager if you need help.
```

## Configuration

Every Jumio SDK instance is initialized using a specific [`sdk.token`][token]. This token contains information about the workflow, credentials, transaction identifiers and other parameters. Configuration of this token allows you to provide your own internal tracking information for the user and their transaction, specify what user information is captured and by which method, as well as preset options to enhance the user journey. Values configured within the [`sdk.token`][token] during your API request will override any corresponding settings configured in the Jumio Portal.

### Session Initialization Best Practices

- Generate SDK tokens just-in-time before SDK launch.
- Implement backend-controlled retry logic.
- Use reportingCriteria and Customer Internal Reference for tracking.
- Ensure runtime permissions are granted before launch.

### Workflow Selection

Use ID verification callback to receive a verification status and verified data positions (see [Callback section](https://documentation.jumio.ai/docs/developer-resources/callback)). Make sure that your customer account is enabled to use this feature. A callback URL can be specified for individual transactions (for URL constraints see chapter **Jumio Callback IP Addresses**). This setting overrides any callback URL you have set in the Jumio Portal. Your callback URL must not contain sensitive data like PII (Personally Identifiable Information) or account login. Set your callback URL using the `callbackUrl` parameter.

Use the correct [workflow definition key](https://documentation.jumio.ai/docs/references/servicesAndworkflow/standardService/standardServices) in order to request a specific workflow. Set your key using the `workflowDefinition.key` parameter.

```
'{
  "customerInternalReference": "CUSTOMER_REFERENCE",
  "workflowDefinition": {
    "key": X,
  },
  "callbackUrl": "YOUR_CALLBACK_URL"
}'
```

For more details, please refer to our [Workflow Description Guide](https://documentation.jumio.ai/docs/references/servicesAndworkflow/standardService/standardServices).

### Transaction Identifiers

There are several options in order to uniquely identify specific transactions. `customerInternalReference` allows you to specify your own unique identifier for a certain scan (max. 100 characters). Use `reportingCriteria`, to identify the scan in your reports (max. 100 characters). You can also set a unique identifier for each user using `userReference` (max. 100 characters).

For more details, please refer to **Request Body** section in our [KYX Guide](https://documentation.jumio.ai/docs/developer-resources/API/CreateUpdateAccounts/creating-and-updating-accounts).

```
'{
  "customerInternalReference": "CUSTOMER_REFERENCE",
  "workflowDefinition": {
    "key": X,
  },
  "reportingCriteria": "YOUR_REPORTING_CRITERIA",
  "userReference": "YOUR_USER_REFERENCE"
}'
```

⚠️&nbsp;&nbsp;**Note:** Transaction identifiers must not contain sensitive data like PII (Personally Identifiable Information) or account login.

### Preselection

You can specify issuing country using [ISO 3166-1 alpha-3](https://en.wikipedia.org/wiki/ISO_3166-1_alpha-3) country codes, as well as ID types to skip selection during the scanning process. In the example down below, Austria ("AUT") and the USA ("USA") have been preselected. PASSPORT and DRIVER_LICENSE have been chosen as preselected document types. If all parameters are preselected and valid and there is only one given combination (one country and one document type), the document selection screen in the SDK can be skipped entirely.

For more details, please refer to **Request Body** section in our [KYX Guide](https://documentation.jumio.ai/docs/developer-resources/API/CreateUpdateAccounts/creating-and-updating-accounts).

```
'{
  "customerInternalReference": "CUSTOMER_REFERENCE",
  "workflowDefinition": {
    "key": X,
    "credentials": [
      {
        "category": "ID",
        "type": {
          "values": ["DRIVING_LICENSE", "PASSPORT"]
        },
        "country": {
          "values": ["AUT", "USA"]
        }
      }
    ]
  }
}'
```

Digital Identity documents can also be preselected by specifying `"DIGITAL_IDENTITY"` as the type. To narrow down to a specific digital identity subtype, use the optional `"subType"` field with a single value. Supported subtypes are: `EIDAS`, `DIGITAL_DRIVING_LICENSE_PDF`. If only one digital identity type is available for the preselected country (and no physical documents), the document selection screen in the SDK can be skipped entirely.

```json
{
  "customerInternalReference": "CUSTOMER_REFERENCE",
  "workflowDefinition": {
    "key": X,
    "credentials": [
      {
        "category": "ID",
        "type": {
          "values": [
            "DIGITAL_IDENTITY"
          ]
        },
        "subType": {
          "values": [
            "EIDAS"
          ]
        },
        "country": {
          "values": [
            "AUT"
          ]
        }
      }
    ]
  }
}
```

### Camera Handling

Use [`cameraFacing`][cameraFacing] attribute of [`Jumio.Scan.View`][jumioScanView] to configure the default camera and set it to `front` or `back`.

```
scanView.cameraFacing = .front
```

Use boolean [`hasFlash`][hasFlash] of [`Jumio.Scan.View`][jumioScanView] to see if flash is available for the current device camera. Use boolean [`flash`][flash] to toggle the camera flash.

## SDK Workflow

Implement the delegate methods of the [`DefaultUIDelegate`][defaultUIDelegate] protocol to be notified of successful initialization, successful scans, and errors. Dismiss the [`Jumio.ViewController`][jumioViewController] instance in your app in case of success or error.

### Initialization

When this method is fired, the SDK has finished initialization and loading tasks, and is ready to use. The error object is only set when an error has occurred (e.g. wrong credentials are set or a network error occurred).

```
sdk.startDefaultUI()
```

### Success

Upon success, the extracted document data is returned within a [`Jumio.Result`][jumioResult] object that includes `workflowExecutionId` and `accountId`. The parameter [`isSuccess`][isSuccess] will be `true`.

```
func jumio(sdk: Jumio.SDK, finished result: Jumio.Result) {
        delegate?.defaultUIDidFinish(with: result)
}
```

### Error

A workflow will result in an error when the user presses the cancel button during the workflow or in an error situation. [`Jumio.Result`][jumioResult] returns `workflowExecutionId` and `accountId`. It will also return a [`Jumio.Error`][jumioError] object, which contains an error code and error message. The parameter [`isSuccess`][isSuccess] will be `false`.

```
func jumio(sdk: Jumio.SDK, finished result: Jumio.Result) {
        delegate?.defaultUIDidFinish(with: result)
}
```

### Retrieving information

The following tables give information on the specification of all data parameters and errors:

- [`Jumio.IDResult`][jumioIDResult]
- [`Jumio.FaceResult`][jumioFaceResult]
- [`Jumio.RejectReason`][jumioRejectReason]
- [`Jumio.Error`][jumioError]

#### Class **_Jumio.IDResult_**

| Parameter        | Type            | Max. length | Description                                                                                                                                                            |
| :--------------- | :-------------- | :---------- | :--------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| issuingCountry   | String          | 3           | Country of issue as [ISO 3166-1 alpha-3](https://en.wikipedia.org/wiki/ISO_3166-1_alpha-3) country code                                                                |
| idType           | String          |             | PASSPORT, DRIVER_LICENSE, IDENTITY_CARD or VISA as provided or selected                                                                                                |
| idSubType        | String          |             | Sub type of the scanned ID                                                                                                                                             |
| firstName        | String          | 100         | First name of the customer                                                                                                                                             |
| lastName         | String          | 100         | Last name of the customer                                                                                                                                              |
| dateOfBirth      | String          |             | Date of birth                                                                                                                                                          |
| issuingDate      | String          |             | Date of issue                                                                                                                                                          |
| expiryDate       | String          |             | Date of expiry                                                                                                                                                         |
| documentNumber   | String          | 100         | Identification number of the document                                                                                                                                  |
| personalNumber   | String          |             | Personal number of the document                                                                                                                                        |
| curp             | String          |             | Unique Population Registry Code                                                                                                                                        |
| gender           | String          |             | Gender M, F or X                                                                                                                                                       |
| nationality      | String          |             | Nationality of the customer                                                                                                                                            |
| placeOfBirth     | String          | 255         | Place of birth                                                                                                                                                         |
| country          | String          |             | Country of residence                                                                                                                                                   |
| address          | String          | 64          | Street name of residence                                                                                                                                               |
| city             | String          | 64          | City of residence                                                                                                                                                      |
| subdivision      | String          | 3           | Last three characters of [ISO 3166-2:US](https://en.wikipedia.org/wiki/ISO_3166-2:US) or [ISO 3166-2:CA](https://en.wikipedia.org/wiki/ISO_3166-2:CA) subdivision code |
| postalCode       | String          | 15          | Postal code of residence                                                                                                                                               |
| mrzLine1         | String          | 50          | MRZ line 1                                                                                                                                                             |
| mrzLine2         | String          | 50          | MRZ line 2                                                                                                                                                             |
| mrzLine3         | String          | 50          | MRZ line 3                                                                                                                                                             |
| extractionMethod | Jumio.Scan.Mode |             | Extraction method used during scanning (manual, barcode, nfc, docFinder)                                                                                               |
| imageData        | Jumio.ImageData |             | Wrapper class for accessing image data of all credential parts from an ID verification session. This feature has to be enabled by your account manager.                |

#### Class **_Jumio.FaceResult_**

| Parameter        | Type            | Max. length | Description                                                                                                                                             |
| :--------------- | :-------------- | :---------- | :------------------------------------------------------------------------------------------------------------------------------------------------------ |
| passed           | Boolean         |             |
| extractionMethod | Jumio.Scan.Mode |             | Extraction method used during scanning (faceManual, liveness, livenessPremium)                                                                          |
| imageData        | Jumio.ImageData |             | Wrapper class for accessing image data of all credential parts from an ID verification session. This feature has to be enabled by your account manager. |

#### Class **_Jumio.RejectReason_**

List of all possible reject reasons returned if Instant Feedback is used. The actually returned reasons depend on the server-side configuration of your merchant:

| Code | Message              | Description                                                 |
| :--- | :------------------- | :---------------------------------------------------------- |
| 104  | DIGITAL_COPY         | Document appears to be a digital copy                       |
| 200  | NOT_READABLE         | Document is not readable                                    |
| 201  | NO_DOC               | No document could be detected                               |
| 206  | MISSING_BACK         | Backside of the document is missing                         |
| 214  | MISSING_FRONT        | Frontside of the document is missing                        |
| 218  | MISSING_BARCODE      | Barcode of the document is missing or not readable          |
| 401  | UNSUPPORTED_DOCUMENT | Frontside or backside of document is unsupported            |
| 501  | INVALID_CERTIFICATE  | Document has no valid certificate, relevant for digital ids |
| 2001 | BLURRY               | Document image is unusable because it is blurry             |
| 2003 | MISSING_PART_DOC     | Part of the document is missing                             |
| 2005 | DAMAGED_DOCUMENT     | Document appears to be damaged                              |
| 2004 | HIDDEN_PART_DOC      | Part of the document is hidden                              |
| 2006 | GLARE                | Document image is unusable because of glare                 |

#### Error Codes

List of all **_error codes_** that are available via the `code` and `message` property of the [`Jumio.Error`][jumioError] object. The first letter (A-Z) represents the error case. The remaining characters are represented by numbers that contain information helping us understand the problem situation ([xx][yyyy]).

|    Code     | Message                                                            | Description                                                   |
| :---------: | :----------------------------------------------------------------- | :------------------------------------------------------------ |
| A[xx][yyyy] | We have encountered a network communication problem                | Retry possible, user decided to cancel                        |
| B[xx][yyyy] | Authentication failed                                              | Secure connection could not be established, retry impossible  |
|  C[xx]0401  | Authentication failed                                              | API credentials invalid, retry impossible                     |
|  E[xx]0000  | No Internet connection available                                   | Retry possible, user decided to cancel                        |
|   F000000   | Scanning not available at this time, please contact the app vendor | Resources cannot be loaded, retry impossible                  |
|   G000000   | Cancelled by end-user                                              | No error occurred                                             |
|   H000000   | The camera is currently not available                              | Camera cannot be initialized, retry impossible                |
|   I000000   | Certificate not valid anymore. Please update your application      | End-to-end encryption key not valid anymore, retry impossible |
|   J000000   | Transaction already finished                                       | User did not complete SDK journey within session lifetime     |
|   N000000   | Scanning not available at this time, please contact the app vendor | Required images are missing to finalize the acquisition       |

⚠️&nbsp;&nbsp;**Note:** Please always include the whole error code when filing an error related issue to our support team.

## Default UI

You can use Jumio SDK with the default theme or specify a custom theme (see [Customization](#customization) for details). Please note that the Jumio SDK launches in portrait mode only.
You can start DefaultUI by calling `startDefaultUI` method on `Jumio.SDK` instance.
Please make sure to include the dependency `Jumio/DefaultUI`.

Optionally, implement `jumio(sdk: Jumio.SDK, logicalError: Jumio.LogicalError)` of the `JumioDefaultUIDelegate` protocol to be notified about logical errors that occur during the Default UI flow. A default empty implementation is provided, so implementing this method is not required.

```
func jumio(sdk: Jumio.SDK, logicalError: Jumio.LogicalError) {
    // handle logical error
}
```

If geolocation is required for the workflow, the Default UI collects the user's location automatically. No additional integration steps are necessary besides adding the usage description described in [Location Handling](#location-handling).

## Custom UI

ID Verification can also be implemented as a **custom scan view.** This means that only the scan view controllers (including the scan overlays) are provided by the SDK.
The handling of the lifecycle, document selection, readability confirmation, error handling, and all other steps necessary to complete a scan have to be handled by the client application that implements the SDK.

The following sequence diagram outlines components, callbacks and functions for a basic ID Verification workflow:

![Custom UI Happy Path Diagram](images/happy_paths/custom_ui_happy_path_diagram.png)

Custom UI enables you to create and use a custom scan view with a plain scanning user interface. In order to do that, initialize the SDK instance by setting [`sdk.token`][token] and [`sdk.dataCenter`][dataCenter]. Specify a `delegate` instance which creates a [`Jumio.Controller`][jumioController].

⚠️&nbsp;__Note:__ Instead of setting a `defaultUIDelegate` property, like you would do for DefaultUI, you need to pass a [`Jumio.Controller.Delegate`][jumioControllerDelegate] to the `start` function.

```
sdk = Jumio.SDK()
sdk?.token = "YOUR_SDK_TOKEN"
sdk?.dataCenter = jumioDataCenter
```

- [`JumioDataCenter`][dataCenter] values: `US`, `EU`, `SG`

Create a [`Jumio.Controller`][jumioController] instance and start the SDK:

```
var controller = Jumio.Controller?
controller = sdk?.start(controllerDelegate)
```

### UI/UX Best Practices

- Launch SDK only after explicit user consent.
- Show pre-permission screens explaining camera use.
- Prompt better lighting for retries.
- Avoid flashlight use by default.
- Use SDK localization.

### Controller Handling

Once the controller is initialized, the following delegate methods will be available to handle [`Jumio.Controller`][jumioController]:

```
// initialization finished
func jumio(controller: Jumio.Controller, didInitializeWith credentialInformations: [Jumio.Credential.Info], consentItems: [Jumio.ConsentItem]?, termsOfUse: Jumio.TermsOfUse?)

// result handling
func jumio(controller: Jumio.Controller, finished result: Jumio.Result)
func jumio(controller: Jumio.Controller, error: Jumio.Error)
func jumio(controller: Jumio.Controller, logicalError: Jumio.LogicalError)
```

#### Consent Handling

To support compliance with various data protection laws, if a user's consent is required the parameter `consentItems` will provide a list of `Jumio.ConsentItem`. Each consent item contains a text, a consent type and an URL that will redirect the user to Jumio's consent details. Each `Jumio.ConsentItem` also provides an attributedText where the text is parsed and link holder is underlined.

If no consent is required, the parameter `consentItems` will be `null`.

Each consent item can be one of two types:

- `Jumio.ConsentType.active`
- `Jumio.ConsentType.passive`

For `active` types, the user needs to accept the consent items explicitly, e.g. by enabling an UISwitch or checking a checkbox for each consent item. For `passive` types, it is enough to present the consent text and URL to the user. The user implicitly accepts the passive consent items by continuing with the journey.

The user can open and continue to the provided consent link if they choose to do so. If the user consents to the Jumio policy, [`controllerHandling?.userConsented(consentItem: Jumio.ConsentItem, decision: Bool)`][userConsented] is required to be called internally before any credential can be initialized and the user journey can continue. If no consent is required, the list of `consentItems` will be `null`. If the user does not consent or if [`controllerHandling?.userConsented(consentItem: Jumio.ConsentItem, decision: Bool)`][userConsented] is not called for all the items inside the`consentItems` list, the user will not be able to continue the user journey.

**_Please note that biometric data protection laws and other laws governing consent can change over time and therefore you must include user consent handling as described above, even if a record of the user’s consent is not required for your current use case._**

⚠️&nbsp;&nbsp;**Note:** Please be aware that in cases where list of `consentItems` is not null, the user **must consent** to Jumio's processing of personal information, including biometric data, and be provided a link to Jumio's Privacy Notice. Do not accept automatically without showing the user any terms.

#### Terms of Use Handling

The `termsOfUse` parameter provides a [`Jumio.TermsOfUse`][jumioTermsOfUse] containing:
- `text`: The localized string containing the terms of use text.
- `url`: The URL to redirect the user to Jumio’s terms of use details.

If the `termsOfUse` parameter is `null`, then it should be ignored.

### Location Handling

If the workflow requires the user's geolocation, [`Jumio.Controller.isLocationRequired`][jumioController] is `true`. In this case, call `startLocating(delegate:)` on the controller and wait for the `.finished` state before starting a credential. The SDK shows the iOS location permission dialog if the permission has not been determined yet and then collects the user's location. If a credential is started before location collection has finished, the logical error `geoLocationRequired` is reported.

⚠️&nbsp;&nbsp;**Note:** Add the `NSLocationWhenInUseUsageDescription` key with a meaningful description to the `Info.plist` of your app.

```
if controller.isLocationRequired {
    controller.startLocating(delegate: self)
} else {
    // start credential
}
```

Implement the `JumioLocationDelegate` protocol (also available as `Jumio.Controller.LocationDelegate`) to be notified about the location state. The method is called on the main actor.

```
func location(state: Jumio.LocationState, error: Jumio.LocationError?) {
    switch state {
    case .locating:
        // show a loading indicator
    case .finished:
        // start credential
    case .error:
        // handle error
    }
}
```

- `Jumio.LocationState` values: `locating`, `finished`, `error`
- `Jumio.LocationError` values: `permissionDenied`, `deviceLocationDisabled`, `timeout`, `failed`. The error is only set if the state is `error`.

Subsequent calls of `startLocating(delegate:)` within the same SDK session immediately report `.finished`.

### Credential Handling

The [`Jumio.Credential`][jumioCredential] object contains all necessary information about the scanning process. You will receive a specific subclass depending on the verification type, such as an [`IDCredential`][jumioIDCredential] for ID Verification or a [`FaceCredential`][jumioFaceCredential] for Selfie Verification.

Initialize the credential and check if it is already preconfigured. If the [`isConfigured`][isConfigured] parameter is true, the credential can be started right away. If you are using digital identities and do not want the user to select a specific document type for physical document scanning, call [`setDefaultDocumentConfiguration()`][setDefaultDocumentConfiguration] on the IDCredential. This allows the user to skip country selection and proceed directly to document scanning.


```
var currentCredential: Jumio.Credential?
currentCredential = controller?.start(credentialInfo: currentCredentialInfo)

if currentCredential?.isConfigured {
   scanSides = currentCredential?.scanSides
   // start next scan part
}
```

If the credential is not yet configured, configuration needs to be set before scanning can be initialized for available countries. In case of ID verification, all available countries for a specific [`IDCredential`][jumioIDCredential] are returned in [`countries`][countries] parameter of the individual credential. Use [`isSupportedConfiguration()`][isSupportedConfiguration] function to check if a certain configuration (e.g. a specific combination of country and documents) is supported for a certain ID credential. Use [`setConfiguration()`][setConfiguration] to set a valid country / document combination:

```
currentCredential.isSupportedConfiguration(country: country, document: document) else { return }
currentCredential.setConfiguration(country: country, document: document)
```

Make sure to initialize credentials in the order defined in the [`Jumio.Credential.Info.order`][jumioCredentialInfoOrder]. If multiple credentials have the same order, you can initialize them in any order.

#### Jumio ID Credential

To use the document found in `Jumio.LookupResult` for the Selfie.Done workflow, a consent value `true` is mandatory. If the user does not want to use the document, an explicit `false` (non-consent) must still be recorded before the process can proceed:

```
let idCredential = ...
// The legalStatment for look up is retrieved from the `Jumio.LegalStatement`
idCredential.userConsented(to: legalStatement, decision: true)
```

If Jumio.IDCredential.fasterVerification enabled, in order to use the document found in `Jumio.LookupResult` for the Selfie.Done workflow, a consent value `true` is mandatory for faster verification. 

```
let idCredential = ...
// The legalStatment for faster verification is retrieved from the `Jumio.FasterVerification`
idCredential.userConsented(to: legalStatement, decision: true)
```

If a look up result is available but not used and the scan part is cancelled, then the last given consent (faster verification consent or look up consent is to be resubmitted).

In case of [`Jumio.IDCredential`][jumioIDCredential], you can retrieve all available countries from [`supportedCountries`][supportedCountries]. After selecting a specific country from that list, you can query available documents for that country by either calling `physicalDocuments(for:)` or `digitalDocuments(for:)`. To configure the [`Jumio.IDCredential`][jumioIDCredential], pass your desired document as well as the country to `setConfiguration()`:

Retrieve the supported countries:

```
let idCredential = ...
let supportedCountries = idCredential.supportedCountries
```

Retrieve the Physical documents for a country:

```
let idCredential = ...
let physicalDocuments = idCredential.physicalDocuments(for: countryCode)
```

Retrieve the Digital documents for a country:

```
let idCredential = ...
let digitalDocuments = idCredential.digitalDocuments(for: countryCode)
```

Set a valid country / document combination:

```
let idCredential = ...
idCredential.setConfiguration(country: country, document: document)
```

Retrieve the first credential part of the credential to start the scanning process by calling:

```
var credentialParts: [Jumio.Credential.Part]?
credentialParts = currentCredential?.parts
```

Check if current [`Credential.Part`][jumioCredentialPart] is the first one:

```
var index = credentialParts?.firstIndex { $0 == previousCredentialPart } ?? 0
index += previousCredentialPart != nil ? 1 : 0
guard credentialParts?.count ?? 0 > index,
              let credentialPart = credentialParts?[index] else { return }
```

- [`Jumio.Credential.Category`][credentialCategory] values: `id`, `face`, `document`

- [`Jumio.Document`][jumioDocument] values: `Jumio.Document.Physical`, `Jumio.Document.Digital`

- [`Jumio.Document.Physical`][jumioPhysicalDocument] represents a single JumioDocumentType and JumioDocumentVariant combination

  - [`Jumio.Document.Physical.DocumentType`][jumioDocumentType] values: `passport`, `visa`, `drivingLicense`, `identityCard`

  - [`Jumio.Document.Physical.DocumentVariant`][jumioDocumentVariant] values: `paper`, `plastic`

- [`Jumio.Document.Digital`][jumioDigitalDocument] represents a digital document ("Digital Identity")

  - [`JumioDigitalDocumentType`][jumiodigitaldocumenttype] values: `TRUST_CHECK`, `EIDAS`, `MASTERCARD`, `DIGITAL_DRIVING_LICENSE_PDF`

#### Jumio Face Credential

In case of [`Jumio.FaceCredential`][jumioFaceCredential], Jumio uses Certified Liveness technology to determine liveness. The mode can be detected by checking the [`Jumio.Scan.Mode`][jumioScanMode] of the [`Jumio.Scan.Part`][jumioScanPart]. Make sure to also implement `faceManual` as a fallback, in case `liveness` is not available.

Retrieve the credential part of the credential to start the scanning process by calling:

```
var credentialPart = [Jumio.Credential.Part]?
var scanPart = credential?.initScanPart(credentialPart, scanPartDelegate: self)
```

⚠️&nbsp;__Note:__ Portrait orientation is required when performing the face credential.

#### Jumio Document Credential

In case of [`Jumio.DocumentCredential`][jumioDocumentCredential], there is the option to either acquire the image using the camera or selecting a file from the device. Call `setConfiguration` with a [`Jumio.Acquire.Mode`][jumioAcquireMode] to select the preferred mode as described in the code documentation.

- [`Jumio.Acquire.Mode`][jumioAcquireMode] values: `camera`, `file`

```
func select(acquireMode: Jumio.Acquire.Mode?) {
        guard let documentCredential = credential as? Jumio.DocumentCredential,
              let acquireMode = acquireMode,
              documentCredential.isSupportedConfiguration(acquireMode: acquireMode) else {
            delegate?.configurationNotSupported()
            return
        }
        documentCredential.setConfiguration(acquireMode: acquireMode)
        delegate?.loaded(scanSides: createViewModels(from: documentCredential.parts))
    }
```

Retrieve the credential part of the credential to start the scanning process by calling:

```
func initScanPart(with credentialPart: Jumio.Credential.Part) {
        guard let scanPart = createScanPart(credentialPart: credentialPart) else { return }
        activeCredentialPart = credentialPart
        self.scanPart = scanPart
        isScanPartFinishable = false
}

```

If [`Jumio.Acquire.Mode`][jumioAcquireMode] `file` is used, the [`JumioFileAttacher`][jumioFileAttacher] needs to be utilized to add a File or FileDescriptor for the selected [`Jumio.Scan.Part`][jumioScanPart].

```
let attacher = Jumio.FileAttacher()
attacher.attach(scanPart: scanPart)
attacher.set(url: "path/to/your/file")

```
Check the [`Jumio.FileRequirements`][jumioFileRequirements] to know the specifications of the file. Currently, the SDK supports `application/pdf`, `image/webp`, `image/jpeg`, `image/png` and `image/heic`.

### ScanPart Handling

The following sequence diagram outlines an overview of ScanPart handling details:
![ScanPart Happy Path Diagram](images/happy_paths/scanpart_happy_path_diagram.png)

Start the scanning process by initializing the scan part. Provide a `Jumio.Credential.Part` from the list below:

- [`Jumio.Credential.Part`][jumioCredentialPart] values: `front`, `back`, `face`, `nfc`, `document`, `multipart`, `digital`, `additionalPart(pageNumber: Int)`

Each [`Jumio.Scan.Part`][jumioScanPart] has an associated `scanMode`. Depending on the scan mode, you need to provide a different user guidance. The following scan modes are available for the different `Jumio.Credential.Part`s:

- [`Jumio.Scan.Mode`][jumioScanMode] values:
  - `front`, `back`, `multipart`: `manual`, `barcode`, `docFinder`
  - `digital`: `web`, `file`
  - `nfc`: `nfc`
  - `face`: `faceManual`, `liveness`, `livenessPremium`
  - `document`: `manual`, `file`

`additionalPart(pageNumber:)` is a server-driven additional page (e.g. an additional passport page) that is captured after the main credential parts. The `pageNumber` identifies the requested page.

During the scanning process, use the `scanPart` delegate method to check on the scanning progress.

#### Scan Steps

A [`Jumio.Scan.Step`][jumioScanStep] is sent via `jumio(scanPart: Jumio.Scan.Part, step: Jumio.Scan.Step, data: Any?)` and covers lifecycle events which require action from the customer to continue the process.

- [`Jumio.Scan.Step`][jumioScanStep] values: `prepare`, `started`, `scanView`, `digitalIdentityView`, `thirdPartyVerification`, `attachFile`, `imageTaken`, `processing`, `nextPart`, `confirmationView`, `retry`, `rejectView`, `canFinish`, `addonScanPart`.

[`prepare`][prepare] is only sent if a scan part requires upfront preparation and the customer should be notified (e.g. by displaying a loading screen).

[`started`][started] is always sent when a scan part is started. If a loading view was triggered before, it can now be dismissed. It additionally returns the started [`Jumio.Credential.Part`][jumioCredentialPart] as data object.

[`scanView`][scanView] is sent, when the scan view should be displayed. On this view, the user will capture a photo or a sequence of photos of a document or of a face with the camera.

[`digitalIdentityView`][digitalIdentityView] is only sent if a scan part is digital and is triggered to indicate that the scan part needs a `Jumio.DigitalIdentity.View` attached.

[`thirdPartyVerification`][thirdPartyVerification] is triggered to indicate that the scan part will switch to a third party's application to continue verification. As this might take some time, showing a loading indicator is recommended.

[`attachFile`][attachFile] is sent, when the user needs to select and upload a file. For this, you should create a [`JumioFileAttacher`][jumioFileAttacher] and provide the document. The step is only sent, when the scan method is `file`.

[`imageTaken`][imageTaken] is triggered as soon as all images of one part are taken. There can't be more than one [`imageTaken`][imageTaken] step during one part. Instead, [`Jumio.Scan.Update.nextPosition`][nextPosition] events are sent, when multiple images are taken.

[`Jumio.Scan.Step.processing`][processing] is triggered when background processing happens. The camera preview is stopped during that step.

When a [`multipart`][multipart] scan part is started, an additional [`nextPart`][nextPart] step is sent after all images from the current part are taken. This signals that another side of the document should be scanned now. The step returns the [`Jumio.Credential.Part`][jumioCredentialPart], which should be scanned next, as data object. We suggest to actively guide the user to move to the next part, e.g. by showing an animation and by disabling the extraction during the animation.

When a confirmation view should be displayed, depending on the outcome either [`Jumio.Scan.Step.confirmationView`][confirmationView] or [`Jumio.Scan.Step.rejectView`][rejectView] is triggered. To display the ScanPart in the confirmation or reject view, instantiate a [`Jumio.Confirmation.Handler`][jumioConfirmationHandler] or [`Jumio.Reject.Handler`][jumioRejectHandler], and simply attach the ScanPart to the handler and render the views once the steps are triggered:

```
func jumio(scanPart: Jumio.Scan.Part, step: Jumio.Scan.Step, data: Any?) {
  switch step {
  case .confirmationView:
    if let scanPart = self.scanPart {
      confirmationHandler?.attach(scanPart: scanPart)
      delegate?.showConfirmationViews()
    }
  case .rejectView:
    // Use the rejectReasons to show the user why the scan was rejected
    let rejectReasons = data as? [Jumio.Credential.Part: Jumio.RejectReason] ?? [:]

    if let scanPart = self.scanPart {
      rejectHandler?.attach(scanPart: scanPart)
      delegate?.showRejectViews()
    }
  }
}

func showRejectViews() {
    rejectHandler?.parts.forEach { part in
        let rejectView = Jumio.Reject.View()
        rejectHandler?.render(part: part, view: rejectView)
        delegate?.display(rejectView)
    }
}
```

The scan part can be confirmed by calling `confirmationHandler?.confirm()` or the scan can be taken again: Either by calling `confirmationHandler?.retake()` in case the scan attempt was successful, or by calling `rejectHandler?.retake()` in case the scan attempt was rejected. (Bad lighting conditions or glare, image was blurry, etc. ...)

The retry scan step returns a data object of type [`Jumio.Retry.Reason`][jumioRetryReason]. On [`retry`][retry], a retry has to be triggered on the credential.

```
func jumio(scanPart: Jumio.Scan.Part, step: Jumio.Scan.Step, data: Any?) {
  case .retry:
    activeRetryReason = data as? Jumio.Retry.Reason
    var code = activeRetryReason?.code
    var message = activeRetryReason?.message
}
```

As soon as the scan part has been confirmed and all processing has been completed [`canFinish`][canFinish] is triggered. `scanPart.finish()` can now be called. During the finish routine the SDK checks if there is an add-on functionality for this part available, e.g. possible NFC scanning after a DocFinder scan part. If an add-on is available, the `addonScanPart` step is triggered.

To see if the finished credential part was the last one of the credential, check `currentCredentialPart == currentCredential?.credentialPart?.last()` Check if the credential is complete by calling [`currentCredential?.isComplete`][isComplete] and finish the current credential by calling [`currentCredential?.finish()`][credentialFinish].

Continue that procedure until all necessary credentials (e.g. `id`, `face`, `document`, `data`) are finished. Check if the last credential is finished with:

```
var index = credentialParts?.firstIndex { $0 == previousCredentialPart } ?? 0
index += previousCredentialPart != nil ? 1 : 0
guard credentialParts?.count ?? 0 > index,
              let credentialPart = credentialParts?[index] else { return }
```

Then call [`controller?.finish()`][controllerFinish] to end the user journey.

#### Scan Updates

[`Jumio.Scan.Update`][jumioScanUpdate]s are sent via `jumio(scanPart: Jumio.Scan.Part, updates update: Jumio.Scan.Update, data: Any?)` and cover scan information that is relevant and might need to be displayed during the scanning process.

- [`Jumio.Scan.Update`][jumioScanUpdate] values: `fallback(FallbackReason)`, `nfcExtractionStarted`, `nfcExtractionProgress`, `nfcExtractionFinished`, `extractionState(ExtractionState)`, `flash(FlashState)`, `nextPosition`, `cameraAvailable`, `extractionProgress(Float)`

  - In case of a `fallback`, the `scanMode` changed and you should adapt the user interface to reflect the new scan mode. For example, if you fallback to a manual scan method, you might want to show a shutter button.
  - `nfcExtractionStarted`, `nfcExtractionProgress`, and `nfcExtractionFinished` make it possible to track the progress of a NFC scan. `nfcExtractionProgress` additionally delivers an integer in the data parameter in the range of 0-100 to signal the progress in the current data group.
  - `extractionState`s signal a desired user behaviour.
  - `flash` signals the enabling or disabling of the camera flash.
  - `nextPosition` signals that the user needs to take a second image, e.g., needs to move the face in a liveness scan.
  - `cameraAvailable` signals that the camera loaded successfully. Note that `cameraAvailable` is also called when the camera facing was successfully changed.
  - `extractionProgress(Float)` provides liveness face scanning extraction progress updates. The parameter defines the progress as a Float between 0.0 and 1.0.

* [`Jumio.Scan.Update.FallbackReason`][jumioFallbackReason] values: `userAction`, `lowPerformance`

  - `userAction` is sent after `scanPart.fallback()` was called.
  - `lowPerformance` is sent, when the device is not capable of running the current `scanMode`.

* [`Jumio.Scan.Update.ExtractionState`][jumioExtractionState]:

  - We send the following extraction states for the scan mode `docFinder`: `centerId`, `tooClose`, `moveCloser`, `holdStraight`, `tilt`, `imageAnalysis`, `rotate`
  - Please note - fallback and camera switch will also not be available during the states `FLASH` and `IMAGE_ANALYSIS`.

  * We send the following extraction states for the scan modes `liveness` and `livenessPremium`: `centerFace`, `faceTooClose`, `moveFaceCloser`, `moveFaceIntoFrame`, `levelEyesAndDevice`, `holdStill`, `tiltFaceUp`, `tiltFaceDown`, `tiltFaceLeft`, `tiltFaceRight`

* [`Jumio.Scan.Update.FlashState`][jumioFlashState] values: `on`, `off`

* [`Jumio.Scan.Update.TiltState`][jumioTiltState] is sent in the data parameter of `jumio(scanPart: Jumio.Scan.Part, updates: Jumio.Scan.Update, data: Any?)` for the update `extractionState(.tilt)` and returns the current tilt angle as well as the target tilt angle.
  - When a tilt update is sent, advise the user to tilt the identity document by e.g. showing an animation or an overlay.

### Result and Error Handling

The method `jumio(controller: Jumio.Controller, finished result: Jumio.Result)` has to be implemented to handle data after a successful scan, which will return [`Jumio.Result`][jumioResult].

```
func jumio(controller: Jumio.Controller, finished result: Jumio.Result) {
        delegate?.controller(finished: result)
        // handle success case
    }
```

⚠️&nbsp;&nbsp;**Note:** We recommend to hide any sensitive data, which you display to the user, when the app goes to the background. This includes the results you receive from us.

The delegate method `jumio(controller: Jumio.Controller, error: Jumio.Error)` has to be implemented to handle data after an unsuccessful scan, which will return [`Jumio.Error`][jumioError]. Check the parameter [`error.isRetryable`][isRetryable] to see if the failed scan attempt can be retried. If an error is not retryable, the only possibility is to cancel the controller. This will result in a finished call with a [`Jumio.Result`][jumioResult] instance containing this error.

```
func jumio(controller: Jumio.Controller, error: Jumio.Error) {
    guard controller === self.controller else { return }
    guard error.isRetryable else {
        Task {
            await controller.cancel()
        }
        return
    }
    ...
    // handle error case
}
```

The delegate method `(controller: Jumio.Controller, error: Jumio.LogicalError)` has to be implemented to handle data after an unsuccessful scan. [`Jumio.LogicalError`][jumioLogicalError] case occurs whenever some kind of logical error occurs. (For example: `.deadCredential: Credential` is returned when a credential has already been finished or canceled and can’t execute any action anymore. Controller has to be finished or canceled before a new one can be initialized.

- [`Jumio.LogicalError`][jumioLogicalError] values: `dependencyWrongVersion`, `notYetImplemented`, `deadController`, `errorNotRetryable`, `needToConsentFirst`, `controllerNotCompleted`, `isBeingFinished`, `multipleCredentials`, `unknownCredential`, `deadCredential`, `credentialNotCompleted`, `multipleScanParts`, `unknownScanPart`, `scanPartNotCompleted`, `deadScanPart`, `noFallbackAvailable`, `takePictureNotAllowed`, `tokenValidationFailed`, `dataCenterValidationFailed`, `pendingLowOrderCredential`, `needConsentForLookupResult`, `needConsentForFasterVerification`, `geoLocationRequired`

```
func jumio(controller: Jumio.Controller, logicalError: Jumio.LogicalError) {
        var logicalErrorMessage: String = ""
        switch logicalError {
        case .dependencyWrongVersion:
            logicalErrorMessage = "3rd party dependency have wrong version"
        case
          ...
          // handle error cases
        @unknown default:
            logicalErrorMessage = "unknown logical error reported"
        }
        delegate?.display(logicalErrorMessage: logicalErrorMessage)
    }
```

#### Instant Feedback

The use of Instant Feedback provides immediate end user feedback by performing a usability check on any image the user took and prompting them to provide a new image immediately if this image is not usable, for example because it is too blurry. Please refer to the [JumioRejectReason table](#class-jumiorejectreason) for a list of all reject possibilities.

#### Error Handling & Retry Strategy

- Categorize errors: soft (retry allowed) vs hard (exit flow).
- On failure: create new accountId or reuse existing accountId with new session.
- Redirect to retry/support screen instead of immediate SDK relaunch.
- Log errors without storing PII.

## Customization

### Customization Tool

[Jumio Surface](https://jumio.github.io/surface-tool) is a web tool that offers the possibility to apply and visualize, in real-time, all available customization options for the Jumio SDK, as well as an export feature to import the applied changes straight into your codebase.

[![Jumio Surface](images/surface_tool.png)](https://jumio.github.io/surface-tool)

### Default UI customization

The surface tool utilizes each screen of Jumio's [Default UI](#default-ui) to visualize all items and colors that can be customized. If you are planning to use the [Default UI](#default-ui) implementation, you can specify the [`Jumio.Theme`][jumioTheme] as a parent style and overriding attributes within this theme.

After customizing the SDK via the surface tool, you can click the `Swift` button in the **Output** menu on the bottom right to copy the code from the theme [`Jumio.Theme`][jumioTheme] to your iOS app's.

You can customize Jumio SDK UI. By using [`Jumio.Theme`][jumioTheme] class you can create your own theme and set it to your Jumio instance. You can use ['our sample app'](../sample/SampleApp/DefaultUI+Customization.swift) as guide to create your theme.

The progress bar shown during liveness face scanning can be customized with `Jumio.Theme.ScanView.loadingbarForeground` and `Jumio.Theme.ScanView.loadingbarBackground`.

#### Dark Mode

[`Jumio.Theme`][jumioTheme] attributes can also be customized for dark mode. For each [`Jumio.Theme.Value`][jumioThemeValue] you can initiate with either only one color or with `light and dark`. If `light and dark` colors have been specified, they will be applied to the modes respectively.
Dark mode will be applied when darkmode is enabled in system settings.

### Custom UI customization

If you implement your own UI, you can still customize how some views provided by the SDK look.
By following the steps explained in [Default UI customization](#default-ui-customization) you can see potential attributes to override.

## Testing & Validation

- Use Jumio official sample apps to validate flows.
- Test on varied device tiers and OS versions.
- Test multiple ID types and lighting conditions.

---

# Security

All SDK related traffic is sent over HTTPS using TLS and public key pinning. Additionally, the information itself within the transmission is also encrypted utilizing **Application Layer Encryption** (ALE). ALE is a Jumio custom-designed security protocol that utilizes RSA-OAEP and AES-256 to ensure that the data cannot be read or manipulated even if the traffic was captured.

## Token Management & Session Security

- Always create SDK tokens server-side.
- Auth tokens are valid for 60 Mins. Kindly reuse them.
- Pass Auth tokens securely using HTTPS only and store in-memory only.
- Never hard-code or store the token creation mechanism on devices.
- Always log accountId and workflowExecutionId.

# Support

## Licenses

The software contains third-party open source software. For more information, see [licenses](../licenses).

This software is based in part on the work of the Independent JPEG Group.

## Contact

If you have any questions regarding our implementation guide please contact Jumio Customer Service at support@jumio.com. The [Jumio online helpdesk](https://support.jumio.com) contains a wealth of information regarding our services including demo videos, product descriptions, FAQs, and other resources that can help to get you started with Jumio.

## Copyright

&copy; Jumio Corporation, 395 Page Mill Road, Suite 150, Palo Alto, CA 94306

The source code and software available on this website (“Software”) is provided by Jumio Corp. or its affiliated group companies (“Jumio”) "as is” and any express or implied warranties, including, but not limited to, the implied warranties of merchantability and fitness for a particular purpose are disclaimed. In no event shall Jumio be liable for any direct, indirect, incidental, special, exemplary, or consequential damages (including but not limited to procurement of substitute goods or services, loss of use, data, profits, or business interruption) however caused and on any theory of liability, whether in contract, strict liability, or tort (including negligence or otherwise) arising in any way out of the use of this Software, even if advised of the possibility of such damage.

In any case, your use of this Software is subject to the terms and conditions that apply to your contractual relationship with Jumio. As regards Jumio’s privacy practices, please see our privacy notice available here: [Privacy Policy](https://www.jumio.com/legal-information/privacy-policy/).

[token]: https://jumio.github.io/mobile-sdk-ios/Jumio/Structs/Jumio/SDK.html#/s:5JumioAAV3SDKC5tokenSSvp
[dataCenter]: https://jumio.github.io/mobile-sdk-ios/Jumio/Structs/Jumio/DataCenter.html
[sdkVersion]: https://jumio.github.io/mobile-sdk-ios/Jumio/Structs/Jumio/SDK.html#/s:5JumioAAV3SDKC17defaultUIDelegateAA0a7DefaultD0_pSgvp
[isJailbroken]: https://jumio.github.io/mobile-sdk-ios/Jumio/Structs/Jumio/SDK.html#/s:5JumioAAV3SDKC12isJailbrokenSbvpZ
[defaultUIDelegate]: https://jumio.github.io/mobile-sdk-ios/Jumio/Structs/Jumio/SDK.html#/s:5JumioAAV3SDKC17defaultUIDelegateAA0a7DefaultD0_pSgvp
[cameraFacing]: https://jumio.github.io/mobile-sdk-ios/Jumio/Classes/JumioScanView.html#/s:5Jumio0A8ScanViewC12cameraFacingA2AV06CameraE0Ovp
[supportedCountries]: https://jumio.github.io/mobile-sdk-ios/Jumio/Structs/Jumio/IDCredential.html#/s:5JumioAAV12IDCredentialC18supportedCountriesSaySSGvp
[hasFlash]: https://jumio.github.io/mobile-sdk-ios/Jumio/Classes/JumioScanView.html#/s:5Jumio0A8ScanViewC8hasFlashSbvp
[flash]: https://jumio.github.io/mobile-sdk-ios/Jumio/Classes/JumioScanView.html#/s:5Jumio0A8ScanViewC5flashSbvp
[isSuccess]: https://jumio.github.io/mobile-sdk-ios/Jumio/Structs/Jumio/Result.html#/s:5JumioAAV6ResultC9isSuccessSbvp
[userConsented]: https://jumio.github.io/mobile-sdk-ios/Jumio/Structs/Jumio/Controller.html#/s:5JumioAAV10ControllerC13userConsentedyyF
[isConfigured]: https://jumio.github.io/mobile-sdk-ios/Jumio/Structs/Jumio/Credential.html#/s:5JumioAAV10CredentialC12isConfiguredSbvp
[setDefaultDocumentConfiguration]: https://jumio.github.io/mobile-sdk-ios/Jumio/Structs/Jumio/IDCredential.html#/s:5JumioAAV12IDCredentialC31setDefaultDocumentConfigurationyyF
[countries]: https://jumio.github.io/mobile-sdk-ios/Jumio/Structs/Jumio/IDCredential.html#/s:5JumioAAV12IDCredentialC9countriesSDySSSayAA0A8Document_pGGvp
[isSupportedConfiguration]: https://jumio.github.io/mobile-sdk-ios/Jumio/Structs/Jumio/IDCredential.html#/s:5JumioAAV12IDCredentialC24isSupportedConfiguration7country8documentSbSS_AB8DocumentVtF
[setConfiguration]: https://jumio.github.io/mobile-sdk-ios/Jumio/Structs/Jumio/IDCredential.html#/s:5JumioAAV12IDCredentialC16setConfiguration7country8documentySS_AB8DocumentVtF
[credentialCategory]: https://jumio.github.io/mobile-sdk-ios/Jumio/Structs/Jumio/Credential.html#/s:5JumioAAV10CredentialC8CategoryO
[prepare]: https://jumio.github.io/mobile-sdk-ios/Jumio/Structs/Jumio/Scan/Step.html#/s:5JumioAAV4ScanV4StepO7prepareyA2FmF
[started]: https://jumio.github.io/mobile-sdk-ios/Jumio/Structs/Jumio/Scan/Step.html#/s:5JumioAAV4ScanV4StepO7startedyA2FmF
[imageTaken]: https://jumio.github.io/mobile-sdk-ios/Jumio/Structs/Jumio/Scan/Step.html#/s:5JumioAAV4ScanV4StepO10imageTakenyA2FmF
[processing]: https://jumio.github.io/mobile-sdk-ios/Jumio/Structs/Jumio/Scan/Step.html#/s:5JumioAAV4ScanV4StepO10processingyA2FmF
[digitalIdentityView]: https://jumio.github.io/mobile-sdk-ios/Jumio/Structs/Jumio/Scan/Step.html#/s:5JumioAAV4ScanV4StepO19digitalIdentityViewyA2FmF
[thirdPartyVerification]: https://jumio.github.io/mobile-sdk-ios/Jumio/Structs/Jumio/Scan/Step.html#/s:5JumioAAV4ScanV4StepO22thirdPartyVerificationyA2FmF
[attachFile]: https://jumio.github.io/mobile-sdk-ios/Jumio/Structs/Jumio/Scan/Step.html#/s:5JumioAAV4ScanV4StepO10attachFileyA2FmF
[scanView]: https://jumio.github.io/mobile-sdk-ios/Jumio/Structs/Jumio/Scan/Step.html#/s:5JumioAAV4ScanV4StepO8scanViewyA2FmF
[confirmationView]: https://jumio.github.io/mobile-sdk-ios/Jumio/Structs/Jumio/Scan/Step.html#/s:5JumioAAV4ScanV4StepO16confirmationViewyA2FmF
[rejectView]: https://jumio.github.io/mobile-sdk-ios/Jumio/Structs/Jumio/Scan/Step.html#/s:5JumioAAV4ScanV4StepO10rejectViewyA2FmF
[canFinish]: https://jumio.github.io/mobile-sdk-ios/Jumio/Structs/Jumio/Scan/Step.html#/s:5JumioAAV4ScanV4StepO9canFinishyA2FmF
[nextPart]: https://jumio.github.io/mobile-sdk-ios/Jumio/Structs/Jumio/Scan/Step.html#/s:5JumioAAV4ScanV4StepO8nextPartyA2FmF
[isComplete]: https://jumio.github.io/mobile-sdk-ios/Jumio/Structs/Jumio/Credential.html#/s:5JumioAAV10CredentialC10isCompleteSbvp
[credentialFinish]: https://jumio.github.io/mobile-sdk-ios/Jumio/Structs/Jumio/Credential.html#/s:5JumioAAV10CredentialC6finishyyF
[controllerFinish]: https://jumio.github.io/mobile-sdk-ios/Jumio/Structs/Jumio/Controller.html#/s:5JumioAAV10ControllerC6finishyyF
[retry]: https://jumio.github.io/mobile-sdk-ios/Jumio/Structs/Jumio/Scan/Step.html#/s:5JumioAAV4ScanV4StepO5retryyA2FmF
[isRetryable]: https://jumio.github.io/mobile-sdk-ios/Jumio/Structs/Jumio/Error.html#/s:5JumioAAV5ErrorV11isRetryableSbvp
[multipart]: https://jumio.github.io/mobile-sdk-ios/Jumio/Structs/Jumio/Credential/Part.html#/s:5JumioAAV10CredentialC4PartO9multipartyA2FmF
[nextPosition]: https://jumio.github.io/mobile-sdk-ios/Jumio/Structs/Jumio/Scan/Update.html#/s:5JumioAAV4ScanV6UpdateO12nextPositionyA2FmF
[jumioScanView]: https://jumio.github.io/mobile-sdk-ios/Jumio/Classes/JumioScanView.html
[jumioTheme]: https://jumio.github.io/mobile-sdk-ios/Jumio/Structs/Jumio/Theme.html
[jumioThemeValue]: https://jumio.github.io/mobile-sdk-ios/Jumio/Structs/Jumio/Theme.html#/s:5JumioAAV5ThemeV5ValueV
[jumioViewController]: https://jumio.github.io/mobile-sdk-ios/Jumio/Classes.html#/c:@M@Jumio@objc(cs)JumioViewController
[jumioResult]: https://jumio.github.io/mobile-sdk-ios/Jumio/Structs/Jumio/Result.html
[jumioIDResult]: https://jumio.github.io/mobile-sdk-ios/Jumio/Structs/Jumio/IDResult.html
[jumioFaceResult]: https://jumio.github.io/mobile-sdk-ios/Jumio/Structs/Jumio/FaceResult.html
[jumioRejectReason]: https://jumio.github.io/mobile-sdk-ios/Jumio/Structs/Jumio/RejectReason.html
[jumioRetryReason]: https://jumio.github.io/mobile-sdk-ios/Jumio/Structs/Jumio/Retry.html#/s:5JumioAAV5RetryV6ReasonC
[jumioError]: https://jumio.github.io/mobile-sdk-ios/Jumio/Structs/Jumio/Error.html
[jumioSetupError]: https://jumio.github.io/mobile-sdk-ios/Jumio/Structs/Jumio/SetupError.html
[jumioLogicalError]: https://jumio.github.io/mobile-sdk-ios/Jumio/Structs/Jumio/LogicalError.html
[jumioController]: https://jumio.github.io/mobile-sdk-ios/Jumio/Structs/Jumio/Controller.html
[jumioControllerDelegate]: https://jumio.github.io/mobile-sdk-ios/Jumio/Protocols/JumioControllerDelegate.html
[jumioCredential]: https://jumio.github.io/mobile-sdk-ios/Jumio/Structs/Jumio/Credential.html
[jumioCredentialInfoOrder]: https://jumio.github.io/mobile-sdk-ios/Jumio/Structs/Jumio/Credential/Info.html#/s:5JumioAAV10CredentialC4InfoV5orderSivp
[jumioIDCredential]: https://jumio.github.io/mobile-sdk-ios/Jumio/Structs/Jumio/IDCredential.html
[jumioPhysicalDocument]: https://jumio.github.io/mobile-sdk-ios/Jumio/Structs/Jumio/PhysicalDocument.html
[jumioDigitalDocument]: https://jumio.github.io/mobile-sdk-ios/Jumio/Structs/Jumio/DigitalDocument.html
[jumiodigitaldocumenttype]: https://jumio.github.io/mobile-sdk-ios/Jumio/Structs/Jumio/DigitalDocument.html
[jumioDocumentCredential]: https://jumio.github.io/mobile-sdk-ios/Jumio/Structs/Jumio/DocumentCredential.html
[jumioDataCredential]: https://jumio.github.io/mobile-sdk-ios/Jumio/Structs/Jumio/DataCredential.html
[jumioFaceCredential]: https://jumio.github.io/mobile-sdk-ios/Jumio/Structs/Jumio/FaceCredential.html
[jumioDocument]: https://jumio.github.io/mobile-sdk-ios/Jumio/Structs/Jumio/Document.html
[jumioDocumentType]: https://jumio.github.io/mobile-sdk-ios/Jumio/Structs/Jumio/PhysicalDocument/DocumentType.html
[jumioDocumentVariant]: https://jumio.github.io/mobile-sdk-ios/Jumio/Structs/Jumio/PhysicalDocument/DocumentVariant.html
[jumioScanStep]: https://jumio.github.io/mobile-sdk-ios/Jumio/Structs/Jumio/Scan/Step.html
[jumioScanUpdate]: https://jumio.github.io/mobile-sdk-ios/Jumio/Structs/Jumio/Scan/Update.html
[jumioScanMode]: https://jumio.github.io/mobile-sdk-ios/Jumio/Structs/Jumio/Scan/Mode.html
[jumioCredentialPart]: https://jumio.github.io/mobile-sdk-ios/Jumio/Structs/Jumio/Credential/Part.html
[jumioScanPart]: https://jumio.github.io/mobile-sdk-ios/Jumio/Structs/Jumio/Scan/Part.html
[jumioConfirmationHandler]: https://jumio.github.io/mobile-sdk-ios/Jumio/Structs/Jumio/Confirmation/Handler.html
[jumioRejectHandler]: https://jumio.github.io/mobile-sdk-ios/Jumio/Structs/Jumio/Reject/Handler.html
[jumioFallbackReason]: https://jumio.github.io/mobile-sdk-ios/Jumio/Structs/Jumio/Scan/Update/FallbackReason.html
[jumioExtractionState]: https://jumio.github.io/mobile-sdk-ios/Jumio/Structs/Jumio/Scan/Update/ExtractionState.html
[jumioFlashState]: https://jumio.github.io/mobile-sdk-ios/Jumio/Structs/Jumio/Scan/Update/FlashState.html
[jumioTiltState]: https://jumio.github.io/mobile-sdk-ios/Jumio/Structs/Jumio/Scan/Update/TiltState.html
[jumioPreloader]: https://jumio.github.io/mobile-sdk-ios/Jumio/Structs/Jumio/Preloader.html
[jumioPreloaderDelegate]: https://jumio.github.io/mobile-sdk-ios/Jumio/Protocols/JumioPreloaderDelegate.html
[jumioAcquireMode]: https://jumio.github.io/mobile-sdk-ios/Jumio/Structs/Jumio/Acquire/Mode.html
[jumioFileAttacher]: https://jumio.github.io/mobile-sdk-ios/Jumio/Structs/Jumio/FileAttacher.html
[jumioFileAttachHelpUrl]: https://jumio.github.io/mobile-sdk-ios/Jumio/Structs/Jumio/FileAttacher.html#/s:5JumioAAV12FileAttacherC7helpUrlSSSgvp
[jumioFileRequirements]: https://jumio.github.io/mobile-sdk-ios/Jumio/Structs/Jumio/FileRequirements.html
[jumioTermsOfUse]: https://jumio.github.io/mobile-sdk-ios/Jumio/Structs/Jumio/TermsOfUse.html
