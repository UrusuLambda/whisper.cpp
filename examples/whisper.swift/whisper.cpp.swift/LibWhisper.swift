import Foundation
import whisper

enum WhisperError: Error {
    case couldNotInitializeContext
}

func normalize(v: [Float]) -> [Float] {
    let length = sqrt(v.map { $0 * $0 }.reduce(0, +))
    return v.map { $0 / length }
}

func cdist(X: [Float], Y: [Float]) -> Float {
    let XNormalized = normalize(v:X)
    let YNormalized = normalize(v:Y)
    return zip(XNormalized, YNormalized).map(*).reduce(0, +)
}


func toTimestamp(t: Int64, comma: Bool = false) -> (String, Float) {
    let msec = t * 10
    let hr = msec / (1000 * 60 * 60)
    var msecRemain = msec - hr * (1000 * 60 * 60)
    let min = msecRemain / (1000 * 60)
    msecRemain = msecRemain - min * (1000 * 60)
    let sec = msecRemain / 1000
    let msecFinal = msecRemain - sec * 1000

    let separator = comma ? "," : "."
    let timestamp = String(format: "%02d:%02d:%02d%@%03d", hr, min, sec, separator, msecFinal)

    return (timestamp, Float(t) * 10.0 / 1000)
}

// Meet Whisper C++ constraint: Don't access from more than one thread at a time.
actor WhisperContext {
    private var context: OpaquePointer

    init(context: OpaquePointer) {
        self.context = context
    }

    deinit {
        whisper_free(context)
    }

    func fullTranscribe(samples: [Float]) {
        // Leave 2 processors free (i.e. the high-efficiency cores).
        let maxThreads = max(1, min(8, cpuCount() - 2))
        print("Selecting \(maxThreads) threads")
        var params = whisper_full_default_params(WHISPER_SAMPLING_BEAM_SEARCH)
        "ja".withCString { ja in
            // Adapted from whisper.objc
            params.print_realtime   = true
            //params.print_progress   = true
            params.print_progress   = false
            params.print_timestamps = true
            params.print_special    = false
            //params.translate        = true
            params.translate        = false
            params.language         = ja
            //params.detect_language  = true
            params.n_threads        = Int32(maxThreads)
            params.offset_ms        = 0
            params.no_context       = true
            params.single_segment   = false
            
            //params.diarize          = true
                    
            params.n_max_text_ctx = -1

            whisper_reset_timings(context)
            print("About to run whisper_full")
            print(params)
            samples.withUnsafeBufferPointer { samples in
                if (whisper_full(context, params, samples.baseAddress, Int32(samples.count)) != 0) {
                    print("Failed to run the model")
                } else {
                    whisper_print_timings(context)
                }
            }
        }
    }
    
    // データクラスの定義
    struct TranscriptionData {
        var startTimeStr: String
        var startTimeFloat: Float
        var endTimeStr: String
        var endTimeFloat: Float
        var voiceIndex: Int
        var similarity: Float?
        var text: String
    }

    // データを作成する関数
    func createTranscriptionData(embeddingFunc : (URL , Double, Double) -> Array<Float>,
                                 url:URL) -> [TranscriptionData] {
        var data: [TranscriptionData] = []
        var prevembedding: [Float] = []
        var embedding: [Float] = []
        var embeddings:[[Float]] = []

        var clustering = AggClustering(minClusterSize: 2, method: "centroid", metric: "cosine", threshold: 0.1)
        for i in 0..<whisper_full_n_segments(context) {
            let (startTimeStr, startTimeFloat) = toTimestamp(t:  whisper_full_get_segment_t0(context, i))
            let (endTimeStr, endTimeFloat) = toTimestamp(t: whisper_full_get_segment_t1(context, i))
            let localEmbedding = embeddingFunc( url,  Double(startTimeFloat),  Double(endTimeFloat))
            embeddings.append(normalize(v: localEmbedding))
        }
        let voiceIndices = clustering.cluster(embeddings: embeddings, minClusters: 2, maxClusters: 2)

        for i in 0..<whisper_full_n_segments(context) {
            var transcriptionData = TranscriptionData(startTimeStr: "",
                                                      startTimeFloat: 0,
                                                      endTimeStr: "",
                                                      endTimeFloat: 0,
                                                      voiceIndex: 0,
                                                      similarity: nil,
                                                      text: "")
            let (startTimeStr, startTimeFloat) = toTimestamp(t:  whisper_full_get_segment_t0(context, i))
            let (endTimeStr, endTimeFloat) = toTimestamp(t: whisper_full_get_segment_t1(context, i))
            
            transcriptionData.startTimeStr = startTimeStr
            transcriptionData.startTimeFloat = startTimeFloat
            transcriptionData.endTimeStr = endTimeStr
            transcriptionData.endTimeFloat = endTimeFloat
            transcriptionData.voiceIndex = voiceIndices[Int(i)]
            transcriptionData.similarity = 0

            embedding = embeddingFunc( url,
                                       Double(transcriptionData.startTimeFloat),
                                       Double(transcriptionData.endTimeFloat))
            if(i != 0){
                let similarity = cdist(X:embedding, Y:prevembedding)
                transcriptionData.similarity = similarity
            }
            prevembedding = embedding

            transcriptionData.text = String.init(cString: whisper_full_get_segment_text(context, i))
            data.append(transcriptionData)
        }
        return data
    }

    // データからtranscriptionを作成する関数
    func createTranscription(from data: [TranscriptionData]) -> String {
        var transcription = ""
        for d in data {
            transcription += "[\(d.startTimeStr) -> \(d.endTimeStr)] : Speaker\(d.voiceIndex)"
            if let sim = d.similarity {
                transcription += " sim(vs prev) \(sim)"
            }
            transcription += "\n\(d.text)\n"
        }
        return transcription
    }


    func getTranscription(embeddingFunc : (URL , Double, Double) -> Array<Float>,
                          url:URL) -> String {
        
        return createTranscription(from: createTranscriptionData(embeddingFunc: embeddingFunc, url: url))
        
        /*
        var transcription = ""
        var prevembedding: [Float] = []
        var embedding: [Float] = []
        var embeddings:[[Float]] = []

        var clustering = AggClustering(minClusterSize: 2, method: "centroid", metric: "cosine", threshold: 0.1)
        for i in 0..<whisper_full_n_segments(context) {
            let (startTimeStr, startTimeFloat) = toTimestamp(t:  whisper_full_get_segment_t0(context, i))
            let (endTimeStr, endTimeFloat) = toTimestamp(t: whisper_full_get_segment_t1(context, i))
            let localEmbedding = embeddingFunc( url,  Double(startTimeFloat),  Double(endTimeFloat))
            //print(normalize(v: localEmbedding))
            embeddings.append(normalize(v: localEmbedding))
        }
        let voiceIndices = clustering.cluster(embeddings: embeddings, minClusters: 2, maxClusters: 2)

        for i in 0..<whisper_full_n_segments(context) {
            //printf("[%s --> %s]  %s\n", to_timestamp(tt0).c_str(), to_timestamp(tt1).c_str(), text.c_str());

            transcription += "["
            let (startTimeStr, startTimeFloat) = toTimestamp(t:  whisper_full_get_segment_t0(context, i))
            transcription += startTimeStr
            transcription += " -> "
            let (endTimeStr, endTimeFloat) = toTimestamp(t: whisper_full_get_segment_t1(context, i))
            transcription += endTimeStr
            transcription += "] : Speaker"
            transcription += String(voiceIndices[Int(i)])
            transcription += " "


            embedding = embeddingFunc( url,  Double(startTimeFloat),  Double(endTimeFloat))
            if(i != 0){
                let similarity = cdist(X:embedding, Y:prevembedding)
                transcription += " sim(vs prev) " + String(similarity)
            }
            prevembedding = embedding

            transcription += "\n"
            transcription += String.init(cString: whisper_full_get_segment_text(context, i))
            transcription += "\n"
            
        }
        return transcription
        */
    }

    static func createContext(path: String) throws -> WhisperContext {
        var params = whisper_context_default_params()
#if targetEnvironment(simulator)
        params.use_gpu = false
        print("Running on the simulator, using CPU")
#endif
        let context = whisper_init_from_file_with_params(path, params)
        if let context {
            return WhisperContext(context: context)
        } else {
            print("Couldn't load model at \(path)")
            throw WhisperError.couldNotInitializeContext
        }
    }
}

fileprivate func cpuCount() -> Int {
    ProcessInfo.processInfo.processorCount
}
