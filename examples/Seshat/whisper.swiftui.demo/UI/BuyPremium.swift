
import SwiftUI
import Foundation
import UIKit
import GoogleMobileAds
import RevenueCat

var MAX_DURATION = 300 //5min

struct PremireSalesView : View{
    var body : some View{
        VStack{
            Text("プレミアム会員特典").padding()
                .foregroundColor(Color(red:43/255, green: 224/255, blue:237/255).opacity(1))
                .font(.system(size: 24, weight: .bold))
                .shadow(color:Color(.white).opacity(0.5), radius: 3, y:0)
            
            VStack(alignment:.trailing){
                HStack{
                    Image(systemName: "rectangle.stack")
                        .padding(5)
                        .frame(width:40, height:40)
                        .foregroundColor(Color(red:27/255, green:170/255, blue:170/255).opacity(1))
                        .background(.white)
                        .font(.system(size: 20, weight: .bold))
                        .cornerRadius(30)
                    Text("プロジェクト数無限!")
                        .foregroundColor(.white)
                        .font(.system(size: 18, weight: .bold))
                    Spacer()
                }.padding(5)
                HStack{
                    Image(systemName: "speaker.wave.3")
                        .padding(5)
                        .frame(width:40, height:40)
                        .foregroundColor(Color(red:27/255, green:170/255, blue:170/255).opacity(1))
                        .background(.white)
                        .font(.system(size: 20, weight: .bold))
                        .cornerRadius(30)

                    Text("自由な文章を読ませられる!")
                        .foregroundColor(.white)
                        .font(.system(size: 18, weight: .bold))
                    Spacer()
                }.padding(5)
                HStack{
                    Image(systemName: "slider.horizontal.below.rectangle")
                        .padding(5)
                        .frame(width:40, height:40)
                        .foregroundColor(Color(red:27/255, green:170/255, blue:170/255).opacity(1))
                        .background(.white)
                        .font(.system(size: 20, weight: .bold))
                        .cornerRadius(30)

                    Text("動画長さ自由!")
                        .foregroundColor(.white)
                        .font(.system(size: 18, weight: .bold))
                    Spacer()
                }.padding(5)
                HStack{
                    Image(systemName: "shared.with.you")
                        .padding(5)
                        .frame(width:40, height:40)
                        .foregroundColor(Color(red:27/255, green:170/255, blue:170/255).opacity(1))
                        .background(.white)
                        .font(.system(size: 20, weight: .bold))
                        .cornerRadius(30)

                    Text("広告一切なし!")
                        .foregroundColor(.white)
                        .font(.system(size: 18, weight: .bold))
                    Spacer()
                }.padding(5)
                
            }
        }
        .padding()
        .frame(maxWidth:320)
        //.background(Color(red:30/255, green:36/255, blue:49/255))
        .cornerRadius(10)
    }
}

struct PremiumTopPartView : View{
    var body : some View{
        Image("Splash")
            .resizable()
         .frame(width: 120, height: 120)
         .clipShape(RoundedRectangle(cornerRadius: 120))
         .padding()

        VStack{
            Image(systemName:"crown")
                .padding()
                .foregroundColor(.white)
                .font(.system(size: 18, weight: .bold, design: .default))
            Text("Seshat's プレミアム会員").foregroundColor(.white)
                .font(.system(size: 24, weight: .bold, design: .default))

        }
    }
}

struct RestoreButton : View{
    @AppStorage("premium") var premium = false

    var body : some View{
        Button(action:{
            Purchases.shared.restorePurchases { customerInfo, error in
                print("When Restored")
                print(error)
                if customerInfo?.entitlements["PremiumMember"]?.isActive == true {
                    premium = true
                }
            }
        }){
            Text("Restore")
                .padding()
                .foregroundColor(.white)
                .font(.system(size: 18))
        }

    }
}

struct PurchaseButtonBody : View{
    var body : some View {
        HStack{
            Image(systemName:"yensign")
                .foregroundColor(.white)
                .font(.system(size: 24, weight: .bold, design: .default))
            Text("500")
                .foregroundColor(.white)
                .font(.system(size: 24, weight: .bold, design: .default))
        }
        .padding(.horizontal, 50)
        .padding(.vertical, 10)
        //.background(Color(red:248/255, green:247/255, blue:241/255))
        .background(Color(red:27/255, green:170/255, blue:170/255))
        .cornerRadius(100)
    }
}


struct PurchaseButton: View{
    @AppStorage("premium") var premium = false
    
    @State private var offerings: Offerings?
    @State private var error: Error?

    var body : some View{
        VStack {
            if let offerings = offerings {
                
                if let package = offerings.current?.availablePackages.first {
                    Button(action:{
                        Purchases.shared.purchase(package: package) { (transaction, customerInfo, error, userCancelled) in
                            print("When Purcahsed")
                            
                            print(userCancelled)
                            if customerInfo?.entitlements["PremiumMember"]?.isActive == true {
                                premium = true
                            }
                        }}){
                            if(premium){
                                HStack{
                                    Image(systemName:"yensign.circle.fill")
                                        .foregroundColor(.white)
                                        .font(.system(size: 24, weight: .bold, design: .default))
                                    Text("購入済み")
                                        .foregroundColor(.white)
                                        .font(.system(size: 24, weight: .bold, design: .default))
                                }
                                .padding(.horizontal, 50)
                                .padding(.vertical, 10)
                                .background(.green)
                                .cornerRadius(100)
                            }else{
                                PurchaseButtonBody()
                            }
                        }
                }
            } else if let error = error {
                if(isDebugMode()){
                    Text("Error: \(error.localizedDescription)")
                }else{
                    Text("読み込みに失敗!")
                        .foregroundColor(.white)
                }
            } else {
                HStack{
                    ProgressView()
                    Text("Loading offerings...")
                        .foregroundColor(.white)
                        .font(.system(size: 14, weight: .bold, design: .default))
                }
            }
        }
        .task {
            do {
                offerings = try await Purchases.shared.offerings()
            } catch let fetchError {
                self.error = fetchError
            }
        }
    }
}

struct PremiumMemberInAppPurchaseView : View{
    @Environment(\.presentationMode) var presentationMode
    @AppStorage("premium") var premium = false

    @State private var offerings: Offerings?
    @State private var error: Error?

    var body : some View{
        ZStack{
            VStack{
                PremiumTopPartView()
                PurchaseButton()
                
                RestoreButton()
                
                PremireSalesView()
                
            }
            
            VStack{
                HStack{
                    Spacer()
                    Button(action:{
                        self.presentationMode.wrappedValue.dismiss()
                    }){
                        Image(systemName:"xmark")
                            .resizable()
                            .frame(width:20, height:20)
                            .foregroundColor(.white)
                    }
                        
                }.padding()
                Spacer()
            }.padding()
        }
        .background(LinearGradient(gradient: Gradient(colors: [Color.pink, Color.purple]), startPoint: .leading, endPoint: .trailing))
        //.background(LinearGradient(gradient: Gradient(colors: [Color(red:131/255,green:188/255,blue:193/255), .white]), startPoint: .leading, endPoint: .trailing))

    }
}
