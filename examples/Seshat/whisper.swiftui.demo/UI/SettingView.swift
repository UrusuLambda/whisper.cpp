//
//  SettingView.swift
//  Sukunabiko
//
//  Created by ThothChildren on 2024/01/18.
//

import SwiftUI
import WebKit
import StoreKit



struct InstallAppView : View{

    @State var imageUrl:String
    @State var appId:String
    @State var appTitle:String
    @State var appSubTitle:String
    
    var body: some View{
        VStack{
            HStack{
                Text("アプリを見てみる")
                    .font(.system(size:12, weight:.bold, design:.default))
                    .foregroundColor(Color(red:45/255,green:55/255,blue:72/255).opacity(0.7))
                Spacer()
            }
            Button(action:{
                //showingSafariView = true
                showStoreProduct()
            }) {
                
                HStack{
                    Image(imageUrl)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 60, height: 60)
                        .cornerRadius(10)
                    //.shadow(radius:3, y:3)
                    
                    
                    VStack(alignment:.leading){
                        Text(appTitle)
                            .font(.system(size:16, weight:.bold, design:.default))
                            .foregroundColor(Color(red:45/255,green:55/255,blue:72/255))
                        Text(appSubTitle)
                            .font(.system(size:10, weight:.bold, design:.default))
                            .foregroundColor(.gray)
                    }
                    
                }
                .padding()
                .frame(height:80)
                .frame(minWidth:240)
                .background(.white)
                .transition(.opacity)
                .cornerRadius(10)
                /*
                 .overlay(
                 RoundedRectangle(cornerRadius: 10)
                 .stroke(Color.gray.opacity(0.2), lineWidth: 2)
                 )
                 */
                .shadow(color:.gray.opacity(0.2), radius:3, y:3)
            }
            .padding()
        }.padding()
    }
    
    
    func showStoreProduct() {
            let parameters = [SKStoreProductParameterITunesItemIdentifier: appId]
            let storeProductViewController = SKStoreProductViewController()
            storeProductViewController.loadProduct(withParameters: parameters) { status, error in
                if status {
                    let viewController = UIApplication.shared.windows.first?.rootViewController
                    viewController?.present(storeProductViewController, animated: true, completion: nil)
                } else {
                    guard let error = error else { return }
                    print(error.localizedDescription)
                }
            }
        }

    
}



struct SeshatVoiceView: View {

    var body: some View {
        VStack{
            Spacer()
            VStack{
                Image("SeshatVoice") // ロゴ画像を表示します
                    .resizable()
                    .scaledToFit()
                    .frame(width: 60, height: 60)
                    .cornerRadius(10)
                    .shadow(radius:3, y:3)
                /*
                Image("Splash")
                    .resizable()
                    .frame(width:60, height:60)
                 */
                HStack{
                    Spacer()
                    Text("SeshatVoiceTitle")
                        .padding()
                        .font(.system(size: 14, weight: .bold, design: .default))
                        .foregroundColor(Color(red: 113 / 255, green: 128 / 255, blue: 150 / 255))
                    Spacer()
                }
                VStack{
                    Text("SeshatVoiceSummary")
                        .font(.custom("NotoSerifJP-Bold", size: 14))
                        .foregroundColor(Color(red: 113 / 255, green: 128 / 255, blue: 150 / 255))
                        .padding()
                        .background(Color(red:236/255, green:245/255, blue:255/255).opacity(0.5)) // うっすらとした白色の背景を追加
                        .cornerRadius(10) // 角丸の四角形を作成
                    
                }.padding()
                
                InstallAppView(imageUrl: "SeshatVoice", appId: "6502270120", appTitle: "SeshatVoice", appSubTitle: String(localized:"SeshatVoiceMerit"))
            }
            Spacer()
        }
        .padding()
        .background(.teal.opacity(0.2))
        .edgesIgnoringSafeArea(.all)
        
    }
}

struct SeshatView: View {

    var body: some View {
        VStack{
            Spacer()
            VStack{
                Image("Splash") // ロゴ画像を表示します
                    .resizable()
                    .scaledToFit()
                    .frame(width: 60, height: 60)
                    .cornerRadius(10)
                    .shadow(radius:3, y:3)
                /*
                Image("Splash")
                    .resizable()
                    .frame(width:60, height:60)
                 */
                HStack{
                    Spacer()
                    Text("AppTitle2")
                        .padding()
                        .font(.system(size: 14, weight: .bold, design: .default))
                        .foregroundColor(Color(red: 113 / 255, green: 128 / 255, blue: 150 / 255))
                    Spacer()
                }
                VStack{
                    Text("AppSummary")
                        .font(.custom("NotoSerifJP-Bold", size: 14))
                        .foregroundColor(Color(red: 113 / 255, green: 128 / 255, blue: 150 / 255))
                        .padding()
                        .background(Color(red:236/255, green:245/255, blue:255/255).opacity(0.5)) // うっすらとした白色の背景を追加
                        .cornerRadius(10) // 角丸の四角形を作成
                    
                }.padding()
                
            }
            Spacer()
        }
        .padding()
        .background(.teal.opacity(0.2))
        .edgesIgnoringSafeArea(.all)
        
    }
}

struct SukunabikoView: View {
    
    var body: some View {
        VStack{
            Spacer()
            VStack{
                Image("Sukunabiko") // ロゴ画像を表示します
                    .resizable()
                    .scaledToFit()
                    .frame(width: 60, height: 60)
                    .cornerRadius(10)
                    .shadow(radius:3, y:3)
                
                /*
                 Image("Sukunabiko")
                 .resizable()
                 .frame(width:60, height:60)
                 */
                HStack{
                    Spacer()
                    Text("SukunabikoTitle")
                        .padding()
                        .font(.system(size: 14, weight: .bold, design: .default))
                        .foregroundColor(Color(red: 113 / 255, green: 128 / 255, blue: 150 / 255))
                    Spacer()
                }
                VStack{
                    Text("SukunabikoDesc")
                        .font(.custom("NotoSerifJP-Bold", size: 14))
                        .foregroundColor(Color(red: 113 / 255, green: 128 / 255, blue: 150 / 255))
                        .padding()
                        .background(Color(red:236/255, green:245/255, blue:255/255).opacity(0.5)) // うっすらとした白色の背景を追加
                        .cornerRadius(10) // 角丸の四角形を作成
                    
                }.padding()
                
                InstallAppView(imageUrl: "Sukunabiko", appId: "6478607983", appTitle: "Sukunabiko", appSubTitle: String(localized:"SukunabikoMerit"))

            }
            Spacer()
        }  
        .padding()
        .background(.pink.opacity(0.2))
        .edgesIgnoringSafeArea(.all)
        
    }
}

struct YouTubeView: UIViewRepresentable {
    let videoID: String

    func makeUIView(context: Context) -> WKWebView {
        return WKWebView()
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {
        guard let url = URL(string: "https://www.youtube.com/embed/\(videoID)") else { return }
        let request = URLRequest(url: url)
        uiView.load(request)
    }
}

struct SarutabikoView: View {
    var body: some View {
        VStack{
            Spacer()
            HStack{
                Spacer()
                Text("SarutabikoState")
                    .foregroundColor(Color(red: 113 / 255, green: 128 / 255, blue: 150 / 255))
                Spacer()
            }
            Spacer()
        }
        .padding()
        .background(.red.opacity(0.2))
        .edgesIgnoringSafeArea(.all)

    }
}

struct ThothChildrenView: View {
    @Environment(\.openURL) var openURL

    var body: some View {
        ScrollView{
            VStack{
                VStack{
                    Image("ThothChildren") // ロゴ画像を表示します
                        .resizable()
                        .scaledToFit()
                        .frame(width: 60, height: 60)
                        .cornerRadius(10)
                        .shadow(radius:3, y:3)

                    /*
                    Image("ThothChildren")
                        .resizable()
                        .frame(width:60, height:60)
                     */
                    HStack{
                        Text("ThothChildrenSubtitle")
                            .padding()
                            .font(.system(size: 14, weight: .bold, design: .default))
                            .foregroundColor(Color(red: 113 / 255, green: 128 / 255, blue: 150 / 255))
                        Spacer()
                    }
                    VStack{
                        Spacer()
                        Text("TCDesc")
                            .font(.custom("NotoSerifJP-Bold", size: 14))
                            .foregroundColor(Color(red: 113 / 255, green: 128 / 255, blue: 150 / 255))
                            .padding()
                            .background(Color(red:236/255, green:245/255, blue:255/255).opacity(0.5)) // うっすらとした白色の背景を追加
                            .cornerRadius(10) // 角丸の四角形を作成
                        Spacer()

                    }.padding()
                    
                    
                    Button(action :{
                        openURL(URL(string: "https://www.youtube.com/channel/UCB5i6ei_zxKbtU4qJ7p4-LQ")!)
                    }){
                        HStack(){
                            Image(systemName:"play.rectangle.fill")
                                .resizable()
                                .frame(width:40,height:30)
                            Image("ThothChildren")
                                .resizable()
                                .frame(width:50, height:50)
                            Text("OpenTCYoutube")
                        }
                    }
                    .padding(.horizontal, 30)
                    .padding(.vertical, 10)
                    .background(.red)
                    .foregroundColor(.white)
                    .cornerRadius(10)
                    .font(.system(size: 16, weight: .bold, design: .default))

                    
                    Button(action :{
                        openURL(URL(string: "http://thothchildren.com/top?page=1")!)
                    }){
                        HStack(){
                            Image("ThothChildren")
                                .resizable()
                                .frame(width:60, height:60)
                            Text("OpenTCWeb")
                        }
                    }
                    .padding(.horizontal, 30)
                    .padding(.vertical, 10)
                    .background(.black)
                    .foregroundColor(.white)
                    .cornerRadius(10)
                    .font(.system(size: 16, weight: .bold, design: .default))
                }
                
                HStack{
                    Text("TCPops")
                        .padding()
                        .font(.system(size: 14, weight: .bold, design: .default))
                        .foregroundColor(Color(red: 113 / 255, green: 128 / 255, blue: 150 / 255))
                    Spacer()
                }.padding()
                VStack{
                    YouTubeView(videoID: "aNdb_RUxtOM")
                    YouTubeView(videoID: "YGfQ-4J-Khk")
                }.padding()
                
            }  

        }
        .padding()
        .background(.teal.opacity(0.2))
        .edgesIgnoringSafeArea(.all)
    }
}

struct UpdateInfoView : View{
    var body : some View {
        VStack{
            Spacer()
            HStack{
                Spacer()
                Text("NoUpdates").font(.system(size: 18, weight: .bold, design: .default))
                    .foregroundColor(Color(red: 113 / 255, green: 128 / 255, blue: 150 / 255))
                Spacer()
            }
            .padding()
            Spacer()
        }.padding()
            .background(.teal.opacity(0.2))
            .edgesIgnoringSafeArea(.all)

    }
}


struct Credit: Identifiable {
    var id = UUID()
    var name: String
    var role: String
    var link: String = ""
}

struct PleaseReviewView : View{
    @Environment(\.requestReview) var requestReview
    
    var body: some View{
        VStack{
            Spacer()
            Text("もしこのアプリが少しでもお役に立てましたら、ぜひ良いレビューをいただけると幸いです!!!")
                .padding()
                .font(.system(size: 14, weight: .bold, design: .default))
                .foregroundColor(.black)
            Button(action:{
                    requestReview()
            }){
                Text("StartReview")
                    .font(.system(size: 18, weight: .bold, design: .default))
                    .foregroundColor(.white)
            }.padding()
                .frame(width:300)
                .background(Color(red:27/255, green:170/255, blue:170/255))
                .cornerRadius(10)
            Spacer()
        }
        .padding()
        .background(.teal.opacity(0.2))
        .edgesIgnoringSafeArea(.all)

    }
}


struct CreditsListView:View {
    let creditsData = [
        Credit(name: "VOICEVOX", role: "音声合成ソフト", link:"https://voicevox.hiroshiba.jp/term/"),
        Credit(name: "OpenJTalk", role: "日本語分析", link:"https://open-jtalk.sourceforge.net/"),
        Credit(name: "VOICEVOX:ずんだもん", role: "", link:"https://zunko.jp/con_ongen_kiyaku.html"),
        Credit(name: "VOICEVOX:四国めたん", role: "", link:"https://zunko.jp/con_ongen_kiyaku.html"),
        Credit(name: "VOICEVOX:春日部つむぎ", role: "", link:"https://tsumugi-official.studio.site/rule"),
        Credit(name: "VOICEVOX:雨晴はう", role: "", link:"https://amehau.com/?page_id=225"),
        Credit(name: "VOICEVOX:波音リツ", role: "", link:"http://canon-voice.com/kiyaku.html"),
        Credit(name: "VOICEVOX:玄野武宏", role: "", link:"https://virvoxproject.wixsite.com/official/voicevoxの利用規約"),
        Credit(name: "VOICEVOX:白上虎太郎", role: "",link:"https://virvoxproject.wixsite.com/official/voicevoxの利用規約"),
        Credit(name: "VOICEVOX:青山龍星", role: "", link:"https://virvoxproject.wixsite.com/official/voicevoxの利用規約"),
        Credit(name: "VOICEVOX:冥鳴ひまり ", role: "", link:"https://meimeihimari.wixsite.com/himari/terms-of-use"),
        Credit(name: "VOICEVOX:九州そら", role: "", link:"https://zunko.jp/con_ongen_kiyaku.html"),
        Credit(name: "VOICEVOX:剣崎雌雄", role: "", link:"https://frontier.creatia.cc/fanclubs/413/posts/4507"),
        Credit(name: "VOICEVOX:WhiteCUL", role:"", link:"https://www.whitecul.com/guideline"),
        Credit(name: "VOICEVOX:ちび式じい", role: "",link:"https://docs.google.com/presentation/d/1AcD8zXkfzKFf2ertHwWRwJuQXjNnijMxhz7AJzEkaI4"),
        Credit(name: "VOICEVOX:櫻歌ミコ", role: "", link:"https://voicevox35miko.studio.site/rule"),
        Credit(name: "VOICEVOX:小夜/SAYO", role: "",link:"https://316soramegu.wixsite.com/sayo-official/guideline"),
        Credit(name: "VOICEVOX:ナースロボ＿タイプＴ", role: "", link:"https://www.krnr.top/rules"),
        Credit(name: "VOICEVOX:†聖騎士 紅桜†", role: "",link:"https://commons.nicovideo.jp/material/nc296132"),
        Credit(name: "VOICEVOX:雀松朱司", role: "",link:"https://virvoxproject.wixsite.com/official/voicevoxの利用規約"),
        Credit(name: "VOICEVOX:麒ヶ島宗麟", role: "",link:"https://virvoxproject.wixsite.com/official/voicevoxの利用規約"),
        Credit(name: "VOICEVOX:春歌ナナ ", role: "",link:"https://nanahira.jp/haruka_nana/guideline.html"),
        Credit(name: "VOICEVOX:猫使アル", role: "",link:"https://nekotukarb.wixsite.com/nekonohako/利用規約"),
        Credit(name: "VOICEVOX:猫使ビィ", role: "",link:"https://nekotukarb.wixsite.com/nekonohako/利用規約"),
        Credit(name: "VOICEVOX:中国うさぎ", role: "",link:"https://zunko.jp/con_ongen_kiyaku.html"),
        Credit(name: "VOICEVOX:栗田まろん", role: "",link:"https://aivoice.jp/character/maron/"),
        Credit(name: "VOICEVOX:あいえるたん", role: "",link:"https://www.infiniteloop.co.jp/special/iltan/terms/"),
        Credit(name: "VOICEVOX:満別花丸", role: "",link:"https://100hanamaru.wixsite.com/manbetsu-hanamaru/rule"),
        Credit(name: "VOICEVOX:琴詠ニア", role: "",link:"https://commons.nicovideo.jp/works/nc315435"),
    ]
    
    var body: some View{
        ScrollView{
            VStack(spacing:0){
                HStack{
                    Text("ThanksTo")
                        .padding()
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(.white)
                    Spacer()
                }     
                .padding()
                    .foregroundColor(.white)

                ForEach(creditsData) { credit in
                    HStack {
                        Text(credit.name)
                            .font(.headline)
                        Spacer()
                        Text(credit.role)
                            .font(.subheadline)
                        if let url = URL(string: credit.link) {
                            Link(destination: url){
                                Image(systemName: "link.circle.fill")
                                    .font(.system(size: 22, weight: .bold))
                                    .foregroundColor(Color(red:43/255, green: 224/255, blue:237/255).opacity(1))
                            }
                            .foregroundColor(Color(red:43/255, green: 224/255, blue:237/255).opacity(1))
                        }else{
                            Image(systemName: "link.circle.fill")
                                .font(.system(size: 22, weight: .bold))
                                .foregroundColor(.gray)
                        }
                    }
                    .padding(.horizontal)
                    .padding(.vertical, 5)
                    .foregroundColor(.white)
                }
                
                VStack{
                    Text("動画作成時のご注意")
                        .padding()
                        .font(.title)
                        .foregroundColor(.white)
                    Text("使用する音声はライセンス遵守の上ご活用ください。提供元のライセンスは下記をご参照ください。")
                    Link("Visit License", destination: URL(string: "https://zunko.jp/con_ongen_kiyaku.html")!)
                        .padding()
                        .foregroundColor(Color(red:43/255, green: 224/255, blue:237/255).opacity(1))
                }
                .padding()
                .foregroundColor(.white)

            }
            .foregroundColor(Color(red:30/255, green:36/255, blue:49/255))
            .background(Color(red:30/255, green:36/255, blue:49/255).edgesIgnoringSafeArea(.all))
        }
        .foregroundColor(Color(red:30/255, green:36/255, blue:49/255))
        .background(Color(red:30/255, green:36/255, blue:49/255).edgesIgnoringSafeArea(.all))
    }
}

struct SettingView: View {
    let sarutabikoUrl = URL(string: "https://sarutabiko.com/sarutabiko.png")
    let thothchildrenUrl = URL(string:"http://img.thothchildren.com/thothchildren.png")

    var body: some View {
        NavigationView {
            List {
                Section(header: Text("Features")) {
                    NavigationLink(destination: SeshatView()) {
                        HStack{
                            Image("Splash").resizable()
                         .frame(width: 30, height: 30)
                         .clipShape(RoundedRectangle(cornerRadius: 60))
                            VStack(alignment: .leading){
                                Text("WhatIsSeshat")
                            }
                            Spacer()
                        }
                    }

                    NavigationLink(destination: PleaseReviewView()) {
                        Text("PleaseReview")
                    }


                    NavigationLink(destination: UpdateInfoView()) {
                        Text("Updates")
                    }
                    NavigationLink(destination: CreditsListView()) {
                        Text("Credits")
                    }
                }
                Section(header: Text("Other")) {
                    NavigationLink(destination: SeshatVoiceView()) {
                        HStack{
                            Image("SeshatVoice")
                                .resizable()
                             .frame(width: 30, height: 30)
                             .clipShape(RoundedRectangle(cornerRadius: 60))
                            /*
                            AsyncImage(url: thothchildrenUrl) { image in
                                       image.resizable()
                                    .frame(width: 30, height: 30)
                                    .clipShape(RoundedRectangle(cornerRadius: 60))
                                   } placeholder: {
                                       Circle()
                                           .frame(width: 30, height: 30)
                                           .foregroundColor(.gray)
                                           .clipShape(RoundedRectangle(cornerRadius: 60))
                                   }
                             */
                            VStack(alignment: .leading){
                                Text("SeshatVoice")
                                Text("SeshatVoiceMerit")
                                    .font(.system(size: 10))
                                    .foregroundColor(Color(red: 113 / 255, green: 128 / 255, blue: 150 / 255))

                            }
                            Spacer()
                        }
                    }
                    NavigationLink(destination: SukunabikoView()) {
                        HStack{
                            Image("Sukunabiko")
                                .resizable()
                             .frame(width: 30, height: 30)
                             .clipShape(RoundedRectangle(cornerRadius: 60))
                            /*
                            AsyncImage(url: thothchildrenUrl) { image in
                                       image.resizable()
                                    .frame(width: 30, height: 30)
                                    .clipShape(RoundedRectangle(cornerRadius: 60))
                                   } placeholder: {
                                       Circle()
                                           .frame(width: 30, height: 30)
                                           .foregroundColor(.gray)
                                           .clipShape(RoundedRectangle(cornerRadius: 60))
                                   }
                             */
                            VStack(alignment: .leading){
                                Text("Sukunabiko")
                                Text("SukunabikoMerit")
                                    .font(.system(size: 10))
                                    .foregroundColor(Color(red: 113 / 255, green: 128 / 255, blue: 150 / 255))

                            }
                            Spacer()
                        }
                    }
                    NavigationLink(destination: SarutabikoView()) {
                        HStack{
                            Image("Sarutabiko").resizable()
                         .frame(width: 30, height: 30)
                         .clipShape(RoundedRectangle(cornerRadius: 60))

                            /*
                            AsyncImage(url: sarutabikoUrl) { image in
                                       image.resizable()
                                    .frame(width: 30, height: 30)
                                    .clipShape(RoundedRectangle(cornerRadius: 60))
                                   } placeholder: {
                                       Circle()
                                           .frame(width: 30, height: 30)
                                           .foregroundColor(.gray)
                                           .clipShape(RoundedRectangle(cornerRadius: 60))
                                   }
                             */
                            VStack(alignment: .leading){
                                Text("Sarutabiko")
                                Text("SarutabikoMerit")
                                    .font(.system(size: 10))
                                    .foregroundColor(Color(red: 113 / 255, green: 128 / 255, blue: 150 / 255))

                            }
                            Spacer()
                        }
                    }
                    NavigationLink(destination: ThothChildrenView()) {
                        HStack{
                            Image("ThothChildren")
                                .resizable()
                             .frame(width: 30, height: 30)
                             .clipShape(RoundedRectangle(cornerRadius: 60))
                            /*
                            AsyncImage(url: thothchildrenUrl) { image in
                                       image.resizable()
                                    .frame(width: 30, height: 30)
                                    .clipShape(RoundedRectangle(cornerRadius: 60))
                                   } placeholder: {
                                       Circle()
                                           .frame(width: 30, height: 30)
                                           .foregroundColor(.gray)
                                           .clipShape(RoundedRectangle(cornerRadius: 60))
                                   }
                             */
                            VStack(alignment: .leading){
                                Text("ThothChildren")
                                Text("TCMerit")
                                    .font(.system(size: 10))
                                    .foregroundColor(Color(red: 113 / 255, green: 128 / 255, blue: 150 / 255))

                            }
                            Spacer()
                        }
                    }
                }
            }
            .navigationTitle(Text("Seshat"))
        }.foregroundColor(Color(red:45/255, green:54/255, blue:73/255))
    }
        

}

struct SettingView_Previews: PreviewProvider {
    static var previews: some View {
        SettingView()
    }
}
