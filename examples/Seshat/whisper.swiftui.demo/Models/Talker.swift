//
//  Talker.swift
//  seshatui
//
//  Created by ThothChildren on 2024/04/21.
//

import SwiftUI
import AVFoundation
import Foundation
import Combine

import voicevox_core

struct VoiceData: Identifiable {
    var id = UUID()
    var fileName: String
    var speakerName: String
    var styleName: String
    var styleID: Int
}

let creditsData = [
    VoiceData(fileName: "0.vvm", speakerName: String(localized:"四国めたん"), styleName: String(localized:"ノーマル"), styleID: 2),
    VoiceData(fileName: "0.vvm", speakerName: String(localized:"四国めたん"), styleName: String(localized:"あまあま"), styleID: 0),
    VoiceData(fileName: "0.vvm", speakerName: String(localized:"四国めたん"), styleName: String(localized:"ツンツン"), styleID: 6),
    VoiceData(fileName: "0.vvm", speakerName: String(localized:"四国めたん"), styleName: String(localized:"セクシー"), styleID: 4),
    VoiceData(fileName: "0.vvm", speakerName: String(localized:"ずんだもん"), styleName: String(localized:"ノーマル"), styleID: 3),
    VoiceData(fileName: "0.vvm", speakerName: String(localized:"ずんだもん"), styleName: String(localized:"あまあま"), styleID: 1),
    VoiceData(fileName: "0.vvm", speakerName: String(localized:"ずんだもん"), styleName: String(localized:"ツンツン"), styleID: 7),
    VoiceData(fileName: "0.vvm", speakerName: String(localized:"ずんだもん"), styleName: String(localized:"セクシー"), styleID: 5),
    VoiceData(fileName: "0.vvm", speakerName: String(localized:"春日部つむぎ"), styleName: String(localized:"ノーマル"), styleID: 8),
    VoiceData(fileName: "0.vvm", speakerName: String(localized:"雨晴はう"), styleName: String(localized:"ノーマル"), styleID: 10),
        VoiceData(fileName: "1.vvm", speakerName: String(localized:"冥鳴ひまり"), styleName: String(localized:"ノーマル"), styleID: 14),
        VoiceData(fileName: "2.vvm", speakerName: String(localized:"九州そら"), styleName: String(localized:"ノーマル"), styleID: 16),
        VoiceData(fileName: "2.vvm", speakerName: String(localized:"九州そら"), styleName: String(localized:"あまあま"), styleID: 15),
        VoiceData(fileName: "2.vvm", speakerName: String(localized:"九州そら"), styleName: String(localized:"ツンツン"), styleID: 18),
        VoiceData(fileName: "2.vvm", speakerName: String(localized:"九州そら"), styleName: String(localized:"セクシー"), styleID: 17),
        VoiceData(fileName: "3.vvm", speakerName: String(localized:"波音リツ"), styleName: String(localized:"ノーマル"), styleID: 9),
        VoiceData(fileName: "3.vvm", speakerName: String(localized:"波音リツ"), styleName: String(localized:"クイーン"), styleID: 65),
        //VoiceData(fileName: "3.vvm", speakerName: "もち子さん", styleName: String(localized:"ノーマル"), styleID: 20),
        //VoiceData(fileName: "3.vvm", speakerName: "もち子さん", styleName: "セクシー／あん子", styleID: 66),
        VoiceData(fileName: "3.vvm", speakerName: String(localized:"中国うさぎ"), styleName: String(localized:"ノーマル"), styleID: 61),
        VoiceData(fileName: "3.vvm", speakerName: String(localized:"中国うさぎ"), styleName: String(localized:"おどろき"), styleID: 62),
        VoiceData(fileName: "3.vvm", speakerName: String(localized:"中国うさぎ"), styleName: String(localized:"こわがり"), styleID: 63),
        VoiceData(fileName: "3.vvm", speakerName: String(localized:"中国うさぎ"), styleName: String(localized:"へろへろ"), styleID: 64),
        VoiceData(fileName: "4.vvm", speakerName: String(localized:"玄野武宏"), styleName: String(localized:"ノーマル"), styleID: 11),
        VoiceData(fileName: "4.vvm", speakerName: String(localized:"青山龍星"), styleName: String(localized:"ノーマル"), styleID: 13),
        VoiceData(fileName: "4.vvm", speakerName: String(localized:"剣崎雌雄"), styleName: String(localized:"ノーマル"), styleID: 21),
        VoiceData(fileName: "5.vvm", speakerName: String(localized:"四国めたん"), styleName: String(localized:"ささやき"), styleID: 36),
        VoiceData(fileName: "5.vvm", speakerName: String(localized:"四国めたん"), styleName: String(localized:"ヒソヒソ"), styleID: 37),
        VoiceData(fileName: "5.vvm", speakerName: String(localized:"ずんだもん"), styleName: String(localized:"ささやき"), styleID: 22),
        VoiceData(fileName: "5.vvm", speakerName: String(localized:"ずんだもん"), styleName: String(localized:"ヒソヒソ"), styleID: 38),
        VoiceData(fileName: "5.vvm", speakerName: String(localized:"九州そら"), styleName: String(localized:"ささやき"), styleID: 19),
        //VoiceData(fileName: "6.vvm", speakerName: "No.7", styleName: String(localized:"ノーマル"), styleID: 29),
        //VoiceData(fileName: "6.vvm", speakerName: "No.7", styleName: "アナウンス", styleID: 30),
        //VoiceData(fileName: "6.vvm", speakerName: "No.7", styleName: "読み聞かせ", styleID: 31),
        //VoiceData(fileName: "7.vvm", speakerName: "後鬼", styleName: "人間 ver.", styleID: 27),
    //VoiceData(fileName: "7.vvm", speakerName: "後鬼", styleName: "ぬいぐるみ ver.", styleID: 28),
    VoiceData(fileName: "8.vvm", speakerName: "WhiteCUL", styleName: String(localized:"ノーマル"), styleID: 23),
    VoiceData(fileName: "8.vvm", speakerName: "WhiteCUL", styleName: String(localized:"たのしい"), styleID: 24),
    VoiceData(fileName: "8.vvm", speakerName: "WhiteCUL", styleName: String(localized:"かなしい"), styleID: 25),
    VoiceData(fileName: "8.vvm", speakerName: "WhiteCUL", styleName: String(localized:"びえーん"), styleID: 26),
    VoiceData(fileName: "9.vvm", speakerName: String(localized:"白上虎太郎"), styleName: String(localized:"ふつう"), styleID: 12),
    VoiceData(fileName: "9.vvm", speakerName: String(localized:"白上虎太郎"), styleName: String(localized:"わーい"), styleID: 32),
    VoiceData(fileName: "9.vvm", speakerName: String(localized:"白上虎太郎"), styleName: String(localized:"びくびく"), styleID: 33),
    VoiceData(fileName: "9.vvm", speakerName: String(localized:"白上虎太郎"), styleName: String(localized:"おこ"), styleID: 34),
    VoiceData(fileName: "9.vvm", speakerName: String(localized:"白上虎太郎"), styleName: String(localized:"びえーん"), styleID: 35),
    VoiceData(fileName: "10.vvm", speakerName: String(localized:"玄野武宏"), styleName: String(localized:"喜び"), styleID: 39),
    VoiceData(fileName: "10.vvm", speakerName: String(localized:"玄野武宏"), styleName: String(localized:"ツンギレ"), styleID: 40),
    VoiceData(fileName: "10.vvm", speakerName: String(localized:"玄野武宏"), styleName: String(localized:"ツンギレ"), styleID: 41),
    VoiceData(fileName: "10.vvm", speakerName: String(localized:"ちび式じい"), styleName: String(localized:"ノーマル"), styleID: 42),
        VoiceData(fileName: "11.vvm", speakerName: String(localized:"櫻歌ミコ"), styleName: String(localized:"ノーマル"), styleID: 43),
        VoiceData(fileName: "11.vvm", speakerName: String(localized:"櫻歌ミコ"), styleName: String(localized:"第二形態"), styleID: 44),
        VoiceData(fileName: "11.vvm", speakerName: String(localized:"櫻歌ミコ"), styleName: String(localized:"ロリ"), styleID: 45),
        VoiceData(fileName: "11.vvm", speakerName: String(localized:"小夜/SAYO"), styleName: String(localized:"ノーマル"), styleID: 46),
        VoiceData(fileName: "11.vvm", speakerName: String(localized:"ナースロボ＿タイプＴ"), styleName: String(localized:"ノーマル"), styleID: 47),
        VoiceData(fileName: "11.vvm", speakerName: String(localized:"ナースロボ＿タイプＴ"), styleName: String(localized:"楽々"), styleID: 48),
        VoiceData(fileName: "11.vvm", speakerName: String(localized:"ナースロボ＿タイプＴ"), styleName: String(localized:"恐怖"), styleID: 49),
        VoiceData(fileName: "11.vvm", speakerName: String(localized:"ナースロボ＿タイプＴ"), styleName: String(localized:"内緒話"), styleID: 50),
        VoiceData(fileName: "12.vvm", speakerName: String(localized:"†聖騎士 紅桜†"), styleName: String(localized:"ノーマル"), styleID: 51),
        VoiceData(fileName: "12.vvm", speakerName: String(localized:"雀松朱司"), styleName: String(localized:"ノーマル"), styleID: 52),
        VoiceData(fileName: "12.vvm", speakerName: String(localized:"麒ヶ島宗麟"), styleName: String(localized:"ノーマル"), styleID: 53),
        VoiceData(fileName: "13.vvm", speakerName: String(localized:"春歌ナナ"), styleName: String(localized:"ノーマル"), styleID: 54),
        VoiceData(fileName: "13.vvm", speakerName: String(localized:"猫使アル"), styleName: String(localized:"ノーマル"), styleID: 55),
        VoiceData(fileName: "13.vvm", speakerName: String(localized:"猫使アル"), styleName: String(localized:"おちつき"), styleID: 56),
        VoiceData(fileName: "13.vvm", speakerName: String(localized:"猫使アル"), styleName: String(localized:"うきうき"), styleID: 57),
        VoiceData(fileName: "13.vvm", speakerName: String(localized:"猫使ビィ"), styleName: String(localized:"ノーマル"), styleID: 58),
        VoiceData(fileName: "13.vvm", speakerName: String(localized:"猫使ビィ"), styleName: String(localized:"おちつき"), styleID: 59),
        VoiceData(fileName: "13.vvm", speakerName: String(localized:"猫使ビィ"), styleName: "人見知り", styleID: 60),
        VoiceData(fileName: "14.vvm", speakerName: String(localized:"栗田まろん"), styleName: String(localized:"ノーマル"), styleID: 67),
        VoiceData(fileName: "14.vvm", speakerName: String(localized:"あいえるたん"), styleName: String(localized:"ノーマル"), styleID: 68),
        VoiceData(fileName: "14.vvm", speakerName: String(localized:"満別花丸"), styleName: String(localized:"ノーマル"), styleID: 69),
        VoiceData(fileName: "14.vvm", speakerName: String(localized:"満別花丸"), styleName: String(localized:"元気"), styleID: 70),
        VoiceData(fileName: "14.vvm", speakerName: String(localized:"満別花丸"), styleName: String(localized:"ささやき"), styleID: 71),
        VoiceData(fileName: "14.vvm", speakerName: String(localized:"満別花丸"), styleName: String(localized:"ぶりっ子"), styleID: 72),
        VoiceData(fileName: "14.vvm", speakerName: String(localized:"満別花丸"), styleName: String(localized:"ボーイ"), styleID: 73),
        VoiceData(fileName: "14.vvm", speakerName: String(localized:"琴詠ニア"), styleName: String(localized:"ノーマル"), styleID: 74)

]



class VoiceVoxManager: NSObject, ObservableObject, AVAudioPlayerDelegate {
    
    var player: AVAudioPlayer?
    var model: OpaquePointer? = nil
    var open_jtalk: OpaquePointer? = nil
    var synthesizer: OpaquePointer? = nil
    
    let didPlayToEndTime = PassthroughSubject<Void, Never>()
    
    var initialized = false
    
    private var loadedFiles: Set<String> = []

    
    func loadModel(modelURL:URL){
        let filename = modelURL.lastPathComponent
        if(loadedFiles.contains(filename)){
            print("Already loaded pass")
            print(filename)
            return
        }
        print("load new voice vox model")
        print(modelURL)
        
        loadedFiles.insert(filename)
        
        //print(modelURL)
        var result = voicevox_voice_model_new_from_path(modelURL.path, &model);
        print(result)
        
        result = voicevox_synthesizer_load_voice_model(synthesizer, model);
        print(result)
        
        voicevox_voice_model_delete(model);
    }
    
    func getAllVVMFiles() -> [URL] {
        let documentsDirectory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        let fileURLs = try? FileManager.default.contentsOfDirectory(at: documentsDirectory, includingPropertiesForKeys: nil, options: .skipsHiddenFiles)
        
        return fileURLs?.filter { $0.pathExtension == "vvm" } ?? []
    }
    
    func loadAllModel(){
        let modelURL = Bundle.main.resourceURL!
            .appendingPathComponent("voicemodels")
            .appendingPathComponent("0.vvm")
        
        //Load 0.vvm
        loadModel(modelURL: modelURL)

        let vvmFiles = getAllVVMFiles()
        vvmFiles.forEach { loadModel(modelURL: $0) }
    }
    
    func initVoiceVox(){
        if !initialized {
            var initialize_options: VoicevoxInitializeOptions = voicevox_make_default_initialize_options()
            
            let dictURL = Bundle.main.resourceURL!
                .appendingPathComponent("open_jtalk_dic_utf_8-1.11")
            //print(dictURL)
            
            var result = voicevox_open_jtalk_rc_new(dictURL.path, &open_jtalk)
            
            result = voicevox_synthesizer_new(open_jtalk,initialize_options,&synthesizer);
            print(result)
            
            voicevox_open_jtalk_rc_delete(open_jtalk);
            
            loadAllModel()
            //voicevox_open_jtalk_rc_delete(open_jtalk);
        }
        
        initialized = true
    }
    
    
    func searchVoiceData(styleID: Int) -> (speakerName: String, styleName: String)? {
        if let voiceData = creditsData.first(where: { $0.styleID == styleID }) {
            return (voiceData.speakerName, voiceData.styleName)
        } else {
            return nil
        }
    }

    
    func talk(speech:String, styleId:VoicevoxStyleId, filename:String = "audio.wav", both:Bool = false)->Void{
        
        if(!initialized){
            print("Not Initialized")
            return
        }
        
        var len: UInt = 0
        var out: UnsafeMutablePointer<UInt8>? = nil
        var result = voicevox_synthesizer_tts(synthesizer,speech, styleId,
                                              voicevox_make_default_tts_options(),
                                              &len, &out);
        
        if let out {
            let wav = Data(bytes: out, count: Int(len))
            
           
            
            if filename.isEmpty || both{
                if player?.isPlaying == true {
                    player?.stop()
                }
                print("playing")
                print(wav)
                player = try? AVAudioPlayer(data: wav)
                player?.delegate = self
                player?.play()
            }
            
            if !filename.isEmpty || both{
                let temporaryDirectory = URL(fileURLWithPath: NSTemporaryDirectory())
                let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
                let filePath = temporaryDirectory.appendingPathComponent(filename)
                
                if FileManager.default.fileExists(atPath: filePath.path){
                    do {
                        try FileManager.default.removeItem(at: filePath)
                        print("Speaker File removed successfully")
                    } catch {
                        print("Failed to remove file: \(error)")
                    }
                }
                
                do{
                    print("Will save in \(filePath.absoluteString)")
                    try wav.write(to: filePath, options: .atomic)
                }catch{
                    print(error)
                }
            }
        } else {
            print("out")
        }
    }
    
    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        // Post a custom notification when the audio finishes playing
        didPlayToEndTime.send(())
        print("Audio did finish playing")
    }
}

let adStrings = ["リテラシーアプリはすくなびこ!", "AI動画作成アプリのセシャト!", "技術と学術のトトチルドレン!", "あなたと一緒にさるたびこ!"]

struct SpeakerSelector : View{
    
    @EnvironmentObject var voiceVoxManager: VoiceVoxManager
    @Binding var selectedStyleID:Int
    
    @State private var playing = false
    @State private var adString = adStrings[0]

    
    @State private var dictArray: [String: Bool] = ["0":true, "1": true, "2":true, "3": true, "4":true, "5": true]

    
    func getFilteredArray()->[VoiceData]{
        return creditsData.filter {credit in
            let indexString = String(credit.styleID)
            if let isRegistered = dictArray[indexString] {
                return isRegistered
            }
            else {
                return false
            }
        }
    }
    
    var body: some View{
        VStack(spacing:3){
            Picker("Select Speaker", selection: $selectedStyleID) {
                ForEach(getFilteredArray()) { credit in
                    Text("\(credit.speakerName)\n(\(credit.styleName))").tag(credit.styleID)
                        .font(.system(size: 10, weight: .bold))
                }
            }
            Button(action:{
                if !playing{
                    playing = true
                    voiceVoxManager.talk(speech: adString, styleId:VoicevoxStyleId(selectedStyleID), filename: "")
                }
            }){
                Image(systemName: playing ? "pause.circle.fill" :"headphones.circle.fill")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(playing ? Color.gray :Color(red:43/255, green: 224/255, blue:237/255).opacity(1))
            }.disabled(playing)
        }
        .padding(0)
        .onAppear(){
            adString = adStrings[Int.random(in: 0...adStrings.count-1)]
            voiceVoxManager.initVoiceVox()
            loadDictArray()
        }
        .onReceive(voiceVoxManager.didPlayToEndTime, perform: { _ in
            print("Playing finished")
            // Your code here
            playing = false
        })
    }
    
    
    func loadDictArray() {
        if let data = UserDefaults.standard.data(forKey: "voiceModels") {
            if let loadedDictArray = try? JSONSerialization.jsonObject(with: data, options: []) as? [String: Bool] {
                dictArray = loadedDictArray
            }
        }
    }
}


struct ShareSheet: UIViewControllerRepresentable {
    let activityItems: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: activityItems, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {
        // No need for updates
    }
}


struct ArbitraryTalkSpeaker : View{
    
    @EnvironmentObject var voiceVoxManager: VoiceVoxManager
    @State var styleId:Int
    
    @State private var playing = false
    @State private var adString = adStrings[0]

    @State private var showEditor = false
    @State private var enteredText = ""
    @State private var displayedText = ""
    @State private var isSharingSheetPresented = false

    @State private var fileURL:URL? = nil
    
    var body: some View{
        VStack(spacing:3){
            Button(action:{
                showEditor = true
            }){
                Image(systemName: playing ? "pause.circle.fill" :"headphones.circle.fill")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(playing ? Color.gray :Color(red:237/255,green:100/255,blue:180/255))
            }.disabled(playing)
        }
        .padding(0)
        .onAppear(){
            voiceVoxManager.initVoiceVox()
        }
        .sheet(isPresented: $showEditor) {
            VStack{
                if let result = voiceVoxManager.searchVoiceData(styleID: styleId) {
                    HStack{
                        Text(result.speakerName + "(" + result.styleName + ")")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(Color(red:43/255, green: 224/255, blue:237/255))
                        Spacer()
                    }.padding()
                }
                TextField("セリフ", text: $enteredText, axis: .vertical)
                    .lineLimit(7, reservesSpace: true)
                    .padding()
                    .font(.system(size: 16))
                //.background(Color.teal.opacity(0.2))
                    .textFieldStyle(.roundedBorder)
                    .toolbar {
                        ToolbarItemGroup(placement: .keyboard) {
                            DissmissKeyboardView()
                        }
                    }
                HStack{
                    Spacer()
                    Button(action: {
                        UIApplication.shared.endEditing()
                    })
                    {
                        Text("完了")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.white)
                    }
                    .padding(10)
                    .font(.system(size: 14, weight: .bold))
                    .background(Color(red:27/255, green:170/255, blue:170/255))
                    .cornerRadius(10)
                }

                
                Spacer()
                
                HStack{
                    Spacer()
                    if let audioFileURL = fileURL{
                        
                        HStack{
                            ShareLink(item: URL(fileURLWithPath: audioFileURL.path)) {
                                HStack{
                                    Image(systemName:"square.and.arrow.down")
                                        .font(.system(size: 18, weight: .bold))
                                    
                                }
                                .padding(10)
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(Color(red:27/255, green:170/255, blue:170/255))
                                .cornerRadius(10)
                            }
                        }.padding()
                    }
                    
                    Button(action: {
                        displayedText = enteredText
                        
                        if !playing{
                            playing = true
                            var speakerName = ""
                            var speakerStyleName = ""
                            if let result = voiceVoxManager.searchVoiceData(styleID: styleId){
                                speakerName = result.speakerName
                                speakerStyleName = result.styleName
                            }
                            
                            let audioFileName = String(displayedText.prefix(16)) +  "_\(speakerName)\(speakerStyleName).wav"
                            voiceVoxManager.talk(speech: displayedText, styleId:VoicevoxStyleId(styleId), filename:audioFileName, both:true)
                            withAnimation{
                                
                                fileURL = FileManager.default.temporaryDirectory.appendingPathComponent(audioFileName)
                            }
                        }
                    })
                    {
                        if !playing {
                            Image(systemName:"speaker.wave.2.bubble.left.fill")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(.white)
                            Text("Talk")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(.white)
                        }else{
                            ProgressView()
                        }
                    }
                    .padding(10)
                    .font(.system(size: 14, weight: .bold))
                    .background(Color(red:27/255, green:170/255, blue:170/255))
                    .cornerRadius(10)
                    
                    Button("Close") {
                        showEditor.toggle()
                    }
                    .padding(10)
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(.white)
                    .cornerRadius(10)
                }.padding()
            }
            .padding(30)
            //.presentationDetents([/*.medium*/ .fraction(0.4) ])
            .ignoresSafeArea()
            .background(Color(red:40/255, green:46/255, blue:69/255)).edgesIgnoringSafeArea(.all)
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    DissmissKeyboardView()
                }
            }

            
        }
        .onReceive(voiceVoxManager.didPlayToEndTime, perform: { _ in
            print("Playing finished")
            // Your code here
            playing = false
        })
    }
}

struct SampleVoiceSpeaker : View{
    
    @EnvironmentObject var voiceVoxManager: VoiceVoxManager
    @State var styleId:Int
    
    @State private var playing = false
    @State private var adString = adStrings[0]

    var body: some View{
        VStack(spacing:3){
            Button(action:{
                if !playing{
                    playing = true
                    voiceVoxManager.talk(speech: adString, styleId:VoicevoxStyleId(styleId), filename:"")
                }
            }){
                Image(systemName: playing ? "pause.circle.fill" :"headphones.circle.fill")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(playing ? Color.gray :Color(red:43/255, green: 224/255, blue:237/255).opacity(1))
            }.disabled(playing)
        }
        .padding(0)
        .onAppear(){
            adString = adStrings[Int.random(in: 0...adStrings.count-1)]
            voiceVoxManager.initVoiceVox()
        }
        .onReceive(voiceVoxManager.didPlayToEndTime, perform: { _ in
            print("Playing finished")
            // Your code here
            playing = false
        })
    }
}



struct SamplerTalker : View{
    @ObservedObject var voiceVoxManager = VoiceVoxManager()
    @State private var selectedStyleID = creditsData[4].styleID
    
    
    var body: some View{
        HStack{
            Picker("Select Speaker", selection: $selectedStyleID) {
                ForEach(creditsData ) { credit in
                    Text("\(credit.speakerName)(\(credit.styleName))").tag(credit.styleID)
                        .font(.system(size: 14, weight: .bold))
                }
            }
            Button(action:{
                voiceVoxManager.talk(speech: "リテラシーアプリはすくなびこ!", styleId:VoicevoxStyleId(selectedStyleID), filename: "")
            }){
                Image(systemName: "headphones.circle.fill")
                    .font(.system(size: 36, weight: .bold))
                    .foregroundColor(Color(red:43/255, green: 224/255, blue:237/255).opacity(1))
            }
        }
        .padding()
        .onAppear(){
            voiceVoxManager.initVoiceVox()
        }
    }
    
}


struct SoundConcatenateTestView :View{
    @EnvironmentObject var voiceVoxManager : VoiceVoxManager
    
    @State private var audioFiles: [URL] = []
    @State private var combinedAudioURL: URL?
    
    @State private var musicId = 0
    
    func generateMusic(){
        if musicId == 0 {
            voiceVoxManager.initVoiceVox()
        }else if musicId == 3 {
            print("Start concatenating")
            concatenateFiles()
            return
        }
        print("Genaration .... : "  +  "audio_concat\(musicId).wav")
        voiceVoxManager.talk(speech: "さるたびこは最高のサービス", styleId:VoicevoxStyleId(musicId+1), filename:"audio_concat\(musicId).wav")
        let documentsDirectory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        let temporaryDirectory = URL(fileURLWithPath: NSTemporaryDirectory())

        audioFiles.append(temporaryDirectory.appendingPathComponent("audio_concat\(musicId).wav"))
                          
        musicId = musicId + 1
    }
    
    func concatenateFiles() -> URL? {
        let composition = AVMutableComposition()
        
        let silenceFile = Bundle.main.url(forResource: "silence", withExtension: "wav", subdirectory: "silence")
        print(silenceFile)
        let silenceAsset = AVURLAsset(url: silenceFile!)
        let silenceTrack = silenceAsset.tracks(withMediaType: AVMediaType.audio).first
        
        let duration = CMTime(seconds: 2, preferredTimescale: 1)
        
        for url in audioFiles {
            let asset = AVURLAsset(url: url)
            let track = asset.tracks(withMediaType: AVMediaType.audio).first
            
            let compositionTrack = composition.addMutableTrack(withMediaType: AVMediaType.audio, preferredTrackID: kCMPersistentTrackID_Invalid)
            
            do {
                try compositionTrack?.insertTimeRange(track!.timeRange, of: track!, at: composition.duration)
                try compositionTrack?.insertTimeRange(silenceTrack!.timeRange, of: silenceTrack!, at: composition.duration)
            } catch {
                print("Error: \(error)")
                return nil
            }
        }
        
        let documentsDirectory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        let temporaryDirectory = URL(fileURLWithPath: NSTemporaryDirectory())

        let outputUrl = temporaryDirectory.appendingPathComponent(UUID().uuidString).appendingPathExtension("m4a")
        
        if let exportSession = AVAssetExportSession(asset: composition, presetName: AVAssetExportPresetAppleM4A) {
            exportSession.outputURL = outputUrl
            exportSession.outputFileType = AVFileType.m4a
            
            exportSession.exportAsynchronously {
                switch exportSession.status {
                case .completed:
                    print("Export completed")
                case .failed:
                    print("Export failed")
                case .cancelled:
                    print("Export cancelled")
                default:
                    break
                }
            }
        }
        
        return outputUrl
    }

    
    var body:some View{
        VStack{
            Button(action:{
                generateMusic()
            }){
                Text("ConcatTest")
                    .foregroundColor(.white)
            }
        }.onReceive(voiceVoxManager.didPlayToEndTime, perform: { _ in
            print("Playing finished")
            // Your code here
            generateMusic()
        })
    }
}

