import Foundation
import SwiftUI
import AVFoundation
import onnxruntime_objc

enum FileError: Error {
    case fileNotFound(String)
}

enum ModelStatus {
    case NONE
    case LOADING
    case LOADED
    case LOAD_FAILED
    case INFERRING
    case INFER_FINISHED
    case DIALIZATION
    case DIALIZATION_DONE
}


@MainActor
class WhisperState: NSObject, ObservableObject/*, AVAudioRecorderDelegate*/ {
    @Published var isModelLoaded = false
    @Published var messageLog = ""
    @Published var transcrptionDatas:[TranscriptionData] = []
    @Published var modelStatus = ModelStatus.NONE
    @Published var canTranscribe = false
    @Published var isRecording = false
    
    @Published var progress = 0
    @Published var remainTime:Float = 0.0
    
    private var whisperContext: WhisperContext?
    /*
    private let recorder = Recorder()
    private var recordedFile: URL? = nil
     */
    //private var audioPlayer: AVAudioPlayer?
    
    
    private var ortEnv : ORTEnv?
    private var ortSession: ORTSession?
    private let kThresholdProbability: Float = 0.80
    
    private var modelUrl: URL? {
        Bundle.main.url(forResource: "ggml-small", withExtension: "bin", subdirectory: "models")
    }
    
    func modelDownloadedUrl() -> URL {
        let documentsDirectory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        let destinationURL = documentsDirectory.appendingPathComponent("ggml-small.bin")
        return destinationURL
    }

    private var sampleUrl: URL? {
        Bundle.main.url(forResource: "Mixdown_1min", withExtension: "wav", subdirectory: "samples")
    }

    private var onnxUrl: URL? {
        Bundle.main.url(forResource: "embedding", withExtension: "onnx", subdirectory: "models")
    }
    

    private enum LoadError: Error {
        case couldNotLocateModel
    }
    
    func reset(){
        transcrptionDatas = []
        modelStatus = ModelStatus.LOADED
    }
    
    override init()  {
        do {
            self.ortEnv =  try ORTEnv(loggingLevel: ORTLoggingLevel.warning)
            
            /*
            let libraryDirectory = FileManager.default.urls(for: .libraryDirectory, in: .userDomainMask).first
            let modelPath = libraryDirectory!.appendingPathComponent("embedding.onnx").path
            
            print(modelPath)
            
            if !FileManager.default.fileExists(atPath: modelPath) {
            }
             */
            let onnxUrl = Bundle.main.url(forResource: "embedding", withExtension: "onnx", subdirectory: "models")
            print(onnxUrl?.path())
            if !FileManager.default.fileExists(atPath: onnxUrl!.path()) {
                print("Not found")
            }else{
                print("Found  : " + onnxUrl!.absoluteString)
            }
            
            self.ortSession =  try ORTSession(env: ortEnv!, modelPath: onnxUrl!.path(), sessionOptions: nil)
        } catch {
            print(error.localizedDescription)
            self.ortEnv = nil
            self.ortSession = nil
        }

        super.init()

        do {
                        
            try loadModel()
            canTranscribe = true
        } catch {
            print(error.localizedDescription)
        }
    }
    
    func updateProgressCallback(progress : Int, remainTime : Float){
        self.progress = progress
        self.remainTime = remainTime
        print(progress)
    }
    
     func loadModel() throws {
        modelStatus = ModelStatus.LOADING

        let modelUrl = modelDownloadedUrl()
        
        if FileManager.default.fileExists(atPath: modelUrl.path){
            /*
            if FileManager.default.fileExists(atPath: modelUrl.path) {
                whisperContext = try WhisperContext.createContext(path: modelUrl.path(), updateProgressCallback:updateProgressCallback)
            }
            else {
                whisperContext = try WhisperContext.createContext(path: modelDownloadedUrl().path(), updateProgressCallback:updateProgressCallback)
            }*/
            whisperContext = try WhisperContext.createContext(path: modelUrl.path(), updateProgressCallback:updateProgressCallback)

            modelStatus = ModelStatus.LOADED
        } else {
            modelStatus = ModelStatus.LOAD_FAILED
        }
    }
    
    func transcribeSample(url : URL? , minSpeakerNum : Int = 2, maxSpeakerNum : Int = 2, language:String = "ja") async {
        if let url = url{
            await transcribeAudio(url, minSpeakerNum: minSpeakerNum, maxSpeakerNum: maxSpeakerNum, language:language)
        } else if let url = sampleUrl{
            await transcribeAudio(url, minSpeakerNum: minSpeakerNum, maxSpeakerNum: maxSpeakerNum, language:language)
        } else {
            messageLog += "Could not locate sample\n"
        }
    }
    
    private func embedding( fileUrl : URL , startSeconds: Double, endSeconds: Double) -> Array<Float> {
        do {
            
            let buffer =  loadAudioData(url:fileUrl, startSeconds:startSeconds, endSeconds:endSeconds)

            guard let floatChannelData = buffer!.floatChannelData else {
                throw FileError.fileNotFound("Failed to get float channel data.")
            }
                
            let wavFileData = Data(
                bytesNoCopy: floatChannelData[0],
                count: Int(buffer!.frameLength) * MemoryLayout<Float>.size,
                deallocator: .none
            )

            var stride : Int = MemoryLayout<Float>.stride
            var datanum : Int = wavFileData.count
            let count : NSNumber = datanum / stride  as NSNumber
            let inputShape: [NSNumber] = [1, 1, count]
            
            if ortSession != nil && ortEnv != nil{
                let input = try ORTValue(
                    tensorData: NSMutableData(data: wavFileData),
                    elementType: ORTTensorElementDataType.float,
                    shape: inputShape)
                
                let outputs = try ortSession!.run(
                    withInputs: ["input": input],
                    outputNames: ["output"],
                    runOptions: nil)
                
                if let output = outputs["output"]{
                    let outputData = try output.tensorData() as Data
                    let logits = outputData.withUnsafeBytes { (buffer: UnsafeRawBufferPointer) in
                        let floatBuffer = buffer.bindMemory(to: Float.self)
                        let logits = Array(UnsafeBufferPointer(start: floatBuffer.baseAddress, count: outputData.count/MemoryLayout<Float>.stride))
                        //print(logits)
                        //return isUser(logits: logits)
                        return logits
                    }
                    return logits
                }else{
                    print("no output data")
                    return []
                }
            }
        }catch{
            print(error.localizedDescription)
            return []
        }
        return []
    }
    
    
    private func transcribeAudio(_ url: URL, minSpeakerNum:Int = 2,maxSpeakerNum:Int = 2, language:String = "ja") async {
        if (!canTranscribe) {
            return
        }
        guard let whisperContext else {
            return
        }
        
        do {
            canTranscribe = false
            messageLog += "Reading wave samples...\n"
            let data = try readAudioSamples(url)

            modelStatus = ModelStatus.INFERRING
            
            messageLog += "Embedding data...\n"

            /*
            let embedding1 = embedding(fileUrl: sampleUrl!, startSeconds: 15, endSeconds: 20)
            //print(embedding1)
            let embedding2 = embedding(fileUrl: sampleUrl!, startSeconds: 5, endSeconds: 10)
            //print(embedding2)
            
            print("similarity")
            print(cdist(X:embedding1, Y:embedding2))
             */

            
            messageLog += "Transcribing data...\n"
            await whisperContext.fullTranscribe(samples: data, language:language)
            modelStatus = ModelStatus.INFER_FINISHED
            modelStatus = ModelStatus.DIALIZATION
            self.transcrptionDatas  = await whisperContext.createTranscriptionData(embeddingFunc: embedding, url: url, minNumber: minSpeakerNum,maxNumber: maxSpeakerNum)
            let text = await whisperContext.createTranscription(from: self.transcrptionDatas)
            modelStatus = ModelStatus.DIALIZATION_DONE


            messageLog += "Done: \(text)\n"
        } catch {
            print(error.localizedDescription)
            messageLog += "\(error.localizedDescription)\n"
        }
        
        canTranscribe = true
    }
    
    func loadAudioData(url: URL, startSeconds:Double, endSeconds:Double) -> AVAudioPCMBuffer? {
        let file: AVAudioFile
        do {
            file = try AVAudioFile(forReading: url)
        } catch {
            print("Error: \(error)")
            return nil
        }

        let format = AVAudioFormat(standardFormatWithSampleRate: file.fileFormat.sampleRate, channels: file.fileFormat.channelCount)

        
        let sampleRate = format!.sampleRate
        
        let startFrame = AVAudioFramePosition(startSeconds * sampleRate)
        let endFrame = AVAudioFramePosition(endSeconds * sampleRate)
        let frameCount = AVAudioFrameCount(endFrame - startFrame)
        
        file.framePosition = startFrame
        
        let buffer: AVAudioPCMBuffer
        do {
            buffer = AVAudioPCMBuffer(pcmFormat: format!, frameCapacity: frameCount)!
            try file.read(into: buffer, frameCount: frameCount)
        } catch {
            print("Error: \(error)")
            return nil
        }

        return buffer
    }
    
    private func getDataFromWavFile(fileUrl: URL,  startSeconds: Double, endSeconds: Double) throws -> (AVAudioBuffer, Data) {
        
        let buffer =  loadAudioData(url:fileUrl, startSeconds: startSeconds, endSeconds: endSeconds)
                   
        guard let floatChannelData = buffer!.floatChannelData else {
            throw FileError.fileNotFound("Failed to get float channel data.")
        }
            
        let data = Data(
            bytesNoCopy: floatChannelData[0],
            count: Int(buffer!.frameLength) * MemoryLayout<Float>.size,
            deallocator: .none
        )
        return (buffer!, data)
         
    }

    
    private func readAudioSamples(_ url: URL) throws -> [Float] {
        return try decodeWaveFile(url)
    }
    
}
