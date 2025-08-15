//
//  Clustering.swift
//  whisper.swiftui
//
//  Created by ThothChildren on 2024/03/16.
//

 import Foundation
 
 /*
func distance(_ a: Point, _ b: Point) -> Double {
    let dx = a.x - b.x
    let dy = a.y - b.y
    return sqrt(dx * dx + dy * dy)
}
 
func agglomerativeClustering(points: [Point]) -> [Cluster] {
    var clusters = points.map { Cluster(points: [$0]) }
    
    while clusters.count > 1 {
        var minDistance = Double.infinity
        var minPair = (0, 0)
        
        for i in 0..<clusters.count {
            for j in i+1..<clusters.count {
                for a in clusters[i].points {
                    for b in clusters[j].points {
                        let d = distance(a, b)
                        if d < minDistance {
                            minDistance = d
                            minPair = (i, j)
                        }
                    }
                }
            }
        }
        
        let newCluster = Cluster(points: clusters[minPair.0].points + clusters[minPair.1].points)
        clusters.remove(at: max(minPair.0, minPair.1))
        clusters.remove(at: min(minPair.0, minPair.1))
        clusters.append(newCluster)
    }
    
    return clusters
}
  */
 
/*
func cdist(_ XA: [[Float]], _ XB: [[Float]]) -> [[Float]] {
    var result = [[Float]](repeating: Float, count: XA.count)
    for i in 0..<XA.count {
        for j in 0..<XB.count {
            result[i][j] = euclidean(XA[i], XB[j])
        }
    }
    return result
}
 */
 
func euclidean(_ vec1: [Float], _ vec2: [Float]) -> Float {
    let diff = zip(vec1, vec2).map { $0 - $1 }
    let sum = diff.reduce(0, { $0 + pow($1, 2) })
    return sqrt(sum)
}

 
import Foundation

func cblas_snrm2(_ N: Int, _ X: [Float], _ incX: Int) -> Float {
    var ssq: Float = 1.0
    var scale: Float = 0.0

    if N < 1 || incX < 1 {
        return 0
    } else if N == 1 {
        return abs(X[0])
    }

    for i in stride(from: 0, to: N, by: incX) {
        if X[i] != 0 {
            let absxi = abs(X[i])
            if scale < absxi {
                ssq = 1 + ssq * (scale / absxi) * (scale / absxi)
                scale = absxi
            } else {
                ssq += (absxi / scale) * (absxi / scale)
            }
        }
    }
    return scale * sqrt(ssq)
}

func cblas_sscal(_ N: Int, _ alpha: Float, _ X: inout [Float], _ incX: Int) {
    if N < 1 || incX < 1 {
        return
    }

    for i in stride(from: 0, to: N, by: incX) {
        X[i] *= alpha
    }
}

// SwiftにはScipyに相当するライブラリがないため、完全な実装は提供できません。
// 以下は、階層的クラスタリングの一部を模倣した疑似コードです。

struct Cluster {
    var points: [[Float]]
}

func linkage(X: [[Float]],  method: String = "single", metrics:String = "euclid") -> [[Float]] {
    var clusters = X.map { Cluster(points: [$0]) }
    var Z = [[Float]]()

    while clusters.count > 1 {
        let (i, j) = argmin(clusters: clusters, method: method, metrics:metrics)
        let newCluster = Cluster(points: clusters[i].points + clusters[j].points)
        let dist = distance(cluster1: clusters[i], cluster2: clusters[j], method: method, metrics:metrics)
        Z.append([Float(i), Float(j), Float(dist), Float(newCluster.points.count)])
        clusters.remove(at: max(i, j))
        clusters.remove(at: min(i, j))
        clusters.append(newCluster)
    }

    return Z
}

func argmin( clusters: [Cluster], method: String, metrics:String) -> (Int, Int) {
    var minDist = Float.infinity
    var keyPair = (0, 0)
    var maxDist = -Float.infinity

    for i in 0..<clusters.count {
        for j in i+1..<clusters.count {
            let dist = distance(cluster1: clusters[i], cluster2: clusters[j], method: method, metrics:metrics)
            if(metrics == "cosine"){
                if dist > maxDist {
                    maxDist = dist
                    keyPair = (i, j)
                }
            }else{
                if dist < minDist {
                    minDist = dist
                    keyPair = (i, j)
                }

            }
        }
    }

    return keyPair
}

func distance(cluster1: Cluster,  cluster2: Cluster, method: String, metrics: String = "euclid") -> Float {
    // ここではユークリッド距離を使用しますが、他の距離計算方法も可能です。
    // "method"引数を使用して、異なる距離計算方法を選択できます。

    var dists: [Float] = []
    for point1 in cluster1.points {
        for point2 in cluster2.points {
            if(metrics == "euclid"){
                let dist = sqrt(zip(point1, point2).map(-).map { $0 * $0 }.reduce(0, +))
                dists.append(dist)
            }else if(metrics == "cosine"){
                let dist = zip(point1, point2).map(*).reduce(0, +)
                dists.append(dist)
            }else{
                assert(true)
            }
        }
    }

    switch method {
    case "single":
        return dists.min()!
    case "complete":
        return dists.max()!
    case "average":
        return Float(dists.reduce(0, +) / Float(dists.count))
    case "centroid":
        return Float(dists.reduce(0, +) / Float(dists.count))
    default:
        return dists.min()!
    }
}
// SwiftにはScipyに相当するライブラリがないため、完全な実装は提供できません。
// 以下は、フラットクラスタリングの一部を模倣した疑似コードです。

func fcluster(Z: [[Float]],  t: Float, criterion: String = "inconsistent") -> [Int] {
    var clusters = Array(0...Z.count + 1)
    var indices = Array(0...Z.count + 1)

    print("fcluster")
    
    for i in 0..<Z.count {
        let cluster1 = Int(Z[i][0])
        let cluster2 = Int(Z[i][1])
        let dist = Z[i][2]

        print(dist)
        
        if(criterion == "similarity"){
            if dist > t {
                let newCluster = max(indices[cluster1], indices[cluster2])
                print(String(cluster1) + " (" + String(indices[cluster1]) + ") and " + String(cluster2) + "("+String(indices[cluster2])+") -> " + String(newCluster))
                let oldCluster1 = indices[cluster1]
                let oldCluster2 = indices[cluster2]
                for j in 0..<clusters.count {
                    if(oldCluster1 == clusters[j]){
                        clusters[j] = newCluster
                    }
                    if(oldCluster2 == clusters[j]){
                        clusters[j] = newCluster
                    }
                }
                print(clusters)
                indices.remove(at:max(cluster1, cluster2))
                indices.remove(at:min(cluster1, cluster2))
                indices.append(newCluster)
            }
        }else{
            if dist <= t {
                let newCluster = max(clusters[cluster1], clusters[cluster2])
                let oldCluster1 = clusters[cluster1]
                let oldCluster2 = clusters[cluster2]
                for j in 0..<clusters.count {
                    if(oldCluster1 == clusters[j]){
                        clusters[j] = newCluster
                    }
                    if(oldCluster2 == clusters[j]){
                        clusters[j] = newCluster
                    }
                }
                indices.remove(at:max(cluster1, cluster2))
                indices.remove(at:min(cluster1, cluster2))
                indices.append(newCluster)
            }
        }
        print(indices)
    }

    return clusters
}


 import Foundation
 
class AggClustering {
    var minClusterSize: Int
    var method: String
    var metric: String
    var threshold: Float
    
    init(minClusterSize: Int, method: String, metric: String, threshold: Float) {
        self.minClusterSize = minClusterSize
        self.method = method
        self.metric = metric
        self.threshold = threshold
    }
    
    func cluster(embeddings: [[Float]], minClusters: Int, maxClusters: Int) -> [Int] {
        let numEmbeddings = embeddings.count
        var minClusterSize = min(self.minClusterSize, max(1, Int(round(0.1 * Float(numEmbeddings)))))
        
        if numEmbeddings == 1 {
            return [0]
        }
        print("Embeddings count")
        print(embeddings.count)
        var embeddings = embeddings
        /*
        if self.metric == "cosine" && ["centroid", "median", "ward"].contains(self.method) {
            for i in 0..<embeddings.count {
                let norm = cblas_snrm2(Int(embeddings[i].count), embeddings[i], 1)
                print(norm)
                cblas_sscal(Int(embeddings[i].count), 1.0 / norm, &embeddings[i], 1)
            }
        }
         */
 
        print("Dendrogram")
        let dendrogram = linkage(X: embeddings, method: self.method, metrics: self.metric)
        print(dendrogram)
        
        var clusters = fcluster( Z : dendrogram, t: self.threshold, criterion: "similarity")
        print(clusters)
        
        print("Counts")
        let counts = NSCountedSet(array: clusters)
        print(counts)
        let largeClusters = clusters.filter { counts.count(for: $0) >= minClusterSize }
        print(largeClusters)
        let numLargeClusters = largeClusters.count
        
        var numClusters: Int = numLargeClusters
        if numLargeClusters < minClusters {
            numClusters = minClusters
        } else if numLargeClusters > maxClusters {
            numClusters = maxClusters
        }
        print(numClusters)
        
        if numLargeClusters != numClusters {
            var _dendrogram = dendrogram
            for i in 0..<numEmbeddings - 1 {
                _dendrogram[i][2] = Float(i)
            }
            
            var bestIteration = numEmbeddings - 1
            var bestNumLargeClusters = 1
            
            for iteration in _dendrogram[2].enumerated().sorted(by: { abs($0.element - self.threshold) < abs($1.element - self.threshold) }).map({ $0.offset }) {
                let newClusterSize = _dendrogram[iteration][3]
                if newClusterSize < Float(minClusterSize) {
                    continue
                }
                
                var clusters = fcluster(Z: _dendrogram, t: Float(iteration), criterion: "distance").map { $0 - 1 }
                let counts = NSCountedSet(array: clusters)
                let largeClusters = clusters.filter { counts.count(for: $0) >= minClusterSize }
                let numLargeClusters = largeClusters.count
                
                if abs(numLargeClusters - numClusters) < abs(bestNumLargeClusters - numClusters) {
                    bestIteration = iteration
                    bestNumLargeClusters = numLargeClusters
                }
                
                if numLargeClusters == numClusters {
                    break
                }
            }
            
            if bestNumLargeClusters != numClusters {
                var clusters = fcluster(Z:_dendrogram, t:Float(bestIteration), criterion: "distance").map { $0 - 1 }
                let counts = NSCountedSet(array: clusters)
                let largeClusters = clusters.filter { counts.count(for: $0) >= minClusterSize }
                let numLargeClusters = largeClusters.count
                print("Found only \(numLargeClusters) clusters. Using a smaller value than \(minClusterSize) for `minClusterSize` might help.")
            }
        }
        
        if numLargeClusters == 0 {
            clusters = Array(repeating: 0, count: clusters.count)
            return clusters
        }
        
        let clusterCounts = NSCountedSet(array: clusters)
        let smallClusters = clusters.filter { clusterCounts.count(for: $0) < minClusterSize }
        if smallClusters.isEmpty {
            return clusters
        }
        
        /*
        var large_centroids = [[Double]]()
        for large_k in large_clusters {
            let cluster_embeddings = embeddings.filter { clusters[$0] == large_k }
            let centroid = mean(cluster_embeddings)
            large_centroids.append(centroid)
        }

        // 次に、2次元配列を垂直方向に結合します。
        let _large_centroids = vstack(large_centroids)
        
        let smallCentroids = smallClusters.map { smallK in
            embeddings.enumerated().filter { clusters[$0.offset] == smallK }.map { $0.element }.reduce(Float, +).map { $0 / Float(embeddings.count) }
        }
        let centroidsCdist = cdist(largeCentroids, smallCentroids, metric: self.metric)
        for (smallK, largeK) in centroidsCdist.enumerated().map({ ($0.offset, $0.element.firstIndex(of: $0.element.min()!)!) }) {
            clusters = clusters.map { $0 == smallClusters[smallK] ? largeClusters[largeK] : $0 }
        }
         */
        
        /*
         # re-assign each small cluster to the most similar large cluster based on their respective centroids
                large_centroids = np.vstack(
                    [
                        np.mean(embeddings[clusters == large_k], axis=0)
                        for large_k in large_clusters
                    ]
                )
                small_centroids = np.vstack(
                    [
                        np.mean(embeddings[clusters == small_k], axis=0)
                        for small_k in small_clusters
                    ]
                )
                centroids_cdist = cdist(large_centroids, small_centroids, metric=self.metric)
                for small_k, large_k in enumerate(np.argmin(centroids_cdist, axis=0)):
                    clusters[clusters == small_clusters[small_k]] = large_clusters[large_k]

                # re-number clusters from 0 to num_large_clusters
                _, clusters = np.unique(clusters, return_inverse=True)
                return clusters
         */
        
        let uniqueClusters = Array(Set(clusters))
        clusters = clusters.map { uniqueClusters.firstIndex(of: $0)! }
        
        return clusters
    }
}
