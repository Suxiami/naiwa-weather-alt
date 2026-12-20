//
//  APIClient.swift
//  NaiwaWeather
//
//  仅构造 GET {baseURL}/weather?lat=&lon=，请求头 X-Api-Token；
//  不硬编码地址 / 令牌，全部从 App Group 读取。
//

import Foundation

final class APIClient {

    enum APIError: LocalizedError, Equatable {
        /// 未配置接口地址或令牌。
        case missingConfiguration
        case invalidURL
        case http(status: Int, message: String)
        case decoding(String)
        case network(String)

        var errorDescription: String? {
            switch self {
            case .missingConfiguration:
                return "尚未配置接口地址或令牌，请前往「设置」页填写后再刷新。"
            case .invalidURL:
                return "接口地址格式不正确，请检查设置中的接口地址。"
            case .http(let status, let message):
                return "请求失败（\(status)）：\(message)"
            case .decoding(let detail):
                return "天气数据解析失败：\(detail)"
            case .network(let detail):
                return "网络连接异常：\(detail)"
            }
        }
    }

    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    /// 请求天气，返回解析结果与原始 JSON Data（供 App Group 缓存写入）。
    func fetchWeather(lat: Double, lon: Double) async throws -> (weather: WeatherData, rawData: Data) {
        guard AppGroupStore.hasAPIConfiguration else {
            throw APIError.missingConfiguration
        }

        guard let request = makeRequest(lat: lat, lon: lon) else {
            throw APIError.invalidURL
        }

        do {
            let (data, response) = try await session.data(for: request)
            guard let http = response as? HTTPURLResponse else {
                throw APIError.network("无效的响应")
            }
            guard (200...299).contains(http.statusCode) else {
                let message = String(data: data, encoding: .utf8)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? "无详细信息"
                throw APIError.http(status: http.statusCode, message: message)
            }

            do {
                let weather = try JSONDecoder().decode(WeatherData.self, from: data)
                return (weather, data)
            } catch {
                throw APIError.decoding(error.localizedDescription)
            }
        } catch let error as APIError {
            throw error
        } catch {
            throw APIError.network(error.localizedDescription)
        }
    }

    // MARK: - 请求构造

    private func makeRequest(lat: Double, lon: Double) -> URLRequest? {
        let base = AppGroupStore.baseURL.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !base.isEmpty else { return nil }

        var components = URLComponents(string: base)
        components?.path = components?.path.hasSuffix("/") == true
            ? (components?.path.dropLast().description ?? "")
            : (components?.path ?? "")
        components?.path.append("/weather")
        components?.queryItems = [
            URLQueryItem(name: "lat", value: String(format: "%.6f", lat)),
            URLQueryItem(name: "lon", value: String(format: "%.6f", lon))
        ]

        guard let url = components?.url else { return nil }

        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue(AppGroupStore.token, forHTTPHeaderField: "X-Api-Token")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.timeoutInterval = 20
        return request
    }
}
