
import SwiftUI
import Foundation
import UIKit
import GoogleMobileAds
//import RevenueCat

var RUN_MODE = "PRODUCT"
func isDebugMode () -> Bool{
    return RUN_MODE == "DEBUG"
}
func isProductMode()-> Bool{
    return RUN_MODE == "PRODUCT"
}

import SwiftUI
import GoogleMobileAds


import GoogleMobileAds

class Reward: NSObject, GADFullScreenContentDelegate, ObservableObject {
    @Published var rewardLoaded: Bool = false
    var rewardedAd: GADRewardedAd?
    public var callbackFunc : ( () -> Void)? = nil

    override init() {
        super.init()
    }

    // リワード広告の読み込み
    func LoadReward() {
        GADRewardedAd.load(withAdUnitID: isDebugMode() ? "ca-app-pub-3940256099942544/1712485313": "ca-app-pub-5308314393131886/1995621609", request: GADRequest()) { (ad, error) in
            if let _ = error {
                print("😭: 読み込みに失敗しました")
                self.rewardLoaded = false
                return
            }
            print("😍: 読み込みに成功しました")
            self.rewardLoaded = true
            self.rewardedAd = ad
            self.rewardedAd?.fullScreenContentDelegate = self
        }
    }

    // リワード広告の表示
    func ShowReward(callback: (()->Void)?) {
        let root = UIApplication.shared.windows.first?.rootViewController
        self.callbackFunc = callback
        if let ad = rewardedAd {
            ad.present(fromRootViewController: root!, userDidEarnRewardHandler: {
                print("😍: 報酬を獲得しました")
                self.rewardLoaded = false
                self.callbackFunc?()
                
                //広告を更新
                self.LoadReward()
            })
        } else {
            print("😭: 広告の準備ができていませんでした")
            self.rewardLoaded = false
            self.LoadReward()
        }
    }
}

// SwiftUI ContentView
struct RewardTestView: View {
    @ObservedObject var reward = Reward()

    var body: some View {
        VStack {
            Text("Welcome to My App")
                .padding()

            Button(action:{
                reward.ShowReward(callback: nil)

            }) {
                Text(reward.rewardLoaded ? "リワード広告表示" : "読み込み中...")
            }.onAppear() {
                reward.LoadReward()
            }
            .disabled(!reward.rewardLoaded)
        }
    }
}


class Interstitial: NSObject, GADFullScreenContentDelegate, ObservableObject {
    @Published var interstitialAdLoaded: Bool = false
    @Published var interstitialAdFailed: Bool = false

    public var callbackFunc : ( () -> Void)? = nil
    
    var interstitialAd: GADInterstitialAd?

    override init() {
        super.init()
    }

    // リワード広告の読み込み
    func loadInterstitial() {
        GADInterstitialAd.load(withAdUnitID:
                                isDebugMode() ? "ca-app-pub-3940256099942544/4411468910":
                                "ca-app-pub-5308314393131886/6481661524",
                               request: GADRequest()) { (ad, error) in
            if let _ = error {
                print("😭: 読み込みに失敗しました")
                self.interstitialAdLoaded = false
                self.interstitialAdFailed = true
                return
            }
            print("😍: 読み込みに成功しました")
            self.interstitialAdLoaded = true
            self.interstitialAdFailed = false
            self.interstitialAd = ad
            self.interstitialAd?.fullScreenContentDelegate = self
        }
    }

    // インタースティシャル広告の表示
    func presentInterstitial(callback: (()->Void)?) {
        self.callbackFunc = callback
        let root = UIApplication.shared.windows.first?.rootViewController
        if let ad = interstitialAd {
            ad.present(fromRootViewController: root!)
            self.interstitialAdLoaded = false
        } else {
            print("😭: 広告の準備ができていませんでした")
            self.interstitialAdLoaded = false
            self.loadInterstitial()
        }
    }
    // 失敗通知
    func ad(_ ad: GADFullScreenPresentingAd, didFailToPresentFullScreenContentWithError error: Error) {
        print("インタースティシャル広告の表示に失敗しました")
        self.interstitialAdLoaded = false
        self.interstitialAdFailed = false
        self.loadInterstitial()
        callbackFunc?()
    }

    // 表示通知
    func adWillPresentFullScreenContent(_ ad: GADFullScreenPresentingAd) {
        print("インタースティシャル広告を表示しました")
        self.interstitialAdLoaded = false
        self.interstitialAdFailed = false
    }

    // クローズ通知
    func adDidDismissFullScreenContent(_ ad: GADFullScreenPresentingAd) {
        print("インタースティシャル広告を閉じました")
        self.interstitialAdLoaded = false
        self.interstitialAdFailed = false
        callbackFunc?()
    }
}

struct AdMobBannerView: UIViewRepresentable {
    func makeUIView(context: Context) -> GADBannerView {
        let banner = GADBannerView(adSize: GADAdSizeBanner) // インスタンスを生成
        // 諸々の設定をしていく
        if( isDebugMode() ){
            banner.adUnitID = "ca-app-pub-3940256099942544/2934735716"
        }else{
            banner.adUnitID = "ca-app-pub-5308314393131886/2288718348"
        }
        
        banner.rootViewController = UIApplication.shared.windows.first?.rootViewController
        banner.load(GADRequest())
        return banner // 最終的にインスタンスを返す
    }

    func updateUIView(_ uiView: GADBannerView, context: Context) {
      // 特にないのでメソッドだけ用意
    }
}

struct RectangleAdMobBannerView: UIViewRepresentable {
    func makeUIView(context: Context) -> GADBannerView {
        let banner = GADBannerView(adSize: GADAdSizeMediumRectangle) // インスタンスを生成
        // 諸々の設定をしていく
        if( isDebugMode() ){
            banner.adUnitID = "ca-app-pub-3940256099942544/2934735716"
        }else{
            banner.adUnitID = "ca-app-pub-5308314393131886/6481661524"
        }
        
        banner.rootViewController = UIApplication.shared.windows.first?.rootViewController
        banner.load(GADRequest())
        return banner // 最終的にインスタンスを返す
    }

    func updateUIView(_ uiView: GADBannerView, context: Context) {
      // 特にないのでメソッドだけ用意
    }
}
