import Foundation

/// Configuration service for loading environment variables from Info.plist
enum Config {
    /// Supabase project URL
    /// - Note: Loaded from Info.plist (injected via .xcconfig)
    static let supabaseURL: URL = {
        guard let urlString = Bundle.main.infoDictionary?["SUPABASE_URL"] as? String,
              !urlString.isEmpty,
              !urlString.contains("your-project-ref"),
              let url = URL(string: urlString) else {
            fatalError("""
                SUPABASE_URL not configured.
                
                Setup instructions:
                1. Create Supabase project at https://app.supabase.com
                2. Create Config.xcconfig file with:
                   SUPABASE_URL = https://your-project-ref.supabase.co
                   SUPABASE_ANON_KEY = your-anon-key
                3. Update .env.local with actual credentials
                4. Add Config.xcconfig to project settings
                
                See SUPABASE_SETUP.md for detailed instructions.
                """)
        }
        return url
    }()
    
    /// Supabase anonymous (public) API key
    /// - Note: Safe for client use — protected by Row-Level Security policies
    static let supabaseAnonKey: String = {
        guard let key = Bundle.main.infoDictionary?["SUPABASE_ANON_KEY"] as? String,
              !key.isEmpty,
              !key.contains("your-anon-key") else {
            fatalError("""
                SUPABASE_ANON_KEY not configured.
                
                Setup instructions:
                1. Get your anon key from Supabase dashboard: Settings > API
                2. Add to Config.xcconfig:
                   SUPABASE_ANON_KEY = your-anon-key
                
                See SUPABASE_SETUP.md for detailed instructions.
                """)
        }
        return key
    }()
    
    /// Validates that all required configuration is present
    /// - Note: Call during app launch to fail fast if config is missing
    static func validate() {
        _ = supabaseURL
        _ = supabaseAnonKey
    }
}
