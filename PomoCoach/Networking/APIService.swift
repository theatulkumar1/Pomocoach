//
//  APIService.swift
//  PomoCoach
//
//  Created by atulkumar on 04/02/26.
//

import Foundation

final class APIService {
    
    static let shared = APIService()
    private init() {}
    
    // CHANGE THIS IP
    private let baseURL = "https://joetta-hypobaric-dominga.ngrok-free.dev"
    
    // MARK: - Predict Procrastination Risk
    func predictRisk(
        request: RiskRequest,
        completion: @escaping (Result<RiskResponse, Error>) -> Void
    ) {
        guard let url = URL(string: "\(baseURL)/predict/procrastination") else { return }
        
        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.httpBody = try? JSONEncoder().encode(request)
        
        URLSession.shared.dataTask(with: req) { data, _, error in
            
            if let error = error {
                DispatchQueue.main.async { completion(.failure(error)) }
                return
            }
            
            guard let data = data else {
                DispatchQueue.main.async { completion(.failure(NSError(domain: "NoData", code: 0))) }
                return
            }
            
            // Decode on the main actor (required when the Decodable conformance is @MainActor-isolated)
            Task { @MainActor in
                do {
                    let response = try JSONDecoder().decode(RiskResponse.self, from: data)
                    completion(.success(response))
                } catch {
                    completion(.failure(error))
                }
            }
            
        }.resume()
    }
}
