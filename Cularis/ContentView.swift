import SwiftUI

struct ContentView: View {
    @State private var supabaseService = SupabaseService.shared
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Image(systemName: "fork.knife")
                    .font(.system(size: 80))
                    .foregroundStyle(.blue)
                
                Text("Cularis")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                
                Text("Professional Restaurant Knowledge Base")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                
                Spacer()
                    .frame(height: 40)
                
                // Auth status indicator
                VStack(spacing: 12) {
                    Text("Supabase Status")
                        .font(.headline)
                    
                    HStack {
                        Circle()
                            .fill(statusColor)
                            .frame(width: 12, height: 12)
                        
                        Text(statusText)
                            .font(.body)
                    }
                }
                .padding()
                .background(Color.secondary.opacity(0.1))
                .cornerRadius(12)
            }
            .padding()
            .navigationTitle("Cularis")
        }
    }
    
    private var statusColor: Color {
        switch supabaseService.authState {
        case .authenticated:
            return .green
        case .unauthenticated:
            return .orange
        case .error:
            return .red
        }
    }
    
    private var statusText: String {
        switch supabaseService.authState {
        case .authenticated(let userId):
            return "Authenticated (User: \(userId.uuidString.prefix(8))...)"
        case .unauthenticated:
            return "Not authenticated"
        case .error(let error):
            return "Error: \(error.localizedDescription)"
        }
    }
}

#Preview {
    ContentView()
}
