import SwiftUI
import AVFoundation
import Network
import CoreBluetooth

@main
struct DolphyApp: App {
    var body: some Scene {
        WindowGroup {
            DolphyHome()
                .preferredColorScheme(.dark)
        }
    }
}

// MARK: - Couleurs

extension Color {
    static let dolphyBackground = Color(red: 0.025, green: 0.04, blue: 0.07)
    static let dolphyCard = Color(red: 0.055, green: 0.085, blue: 0.12)
    static let dolphyCyan = Color(red: 0.1, green: 0.85, blue: 0.95)
    static let dolphyGreen = Color(red: 0.15, green: 0.95, blue: 0.55)
}

// MARK: - Accueil

struct DolphyHome: View {
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView()
                .tabItem {
                    Label("Accueil", systemImage: "house.fill")
                }
                .tag(0)

            ToolsView()
                .tabItem {
                    Label("Outils", systemImage: "wrench.and.screwdriver.fill")
                }
                .tag(1)

            SamsungView()
                .tabItem {
                    Label("Samsung TV", systemImage: "tv")
                }
                .tag(2)

            SettingsView()
                .tabItem {
                    Label("Réglages", systemImage: "gearshape.fill")
                }
                .tag(3)
        }
        .tint(.dolphyCyan)
    }
}

// MARK: - Fond

struct DolphyBackground: View {
    var body: some View {
        LinearGradient(
            colors: [
                .dolphyBackground,
                Color(red: 0.02, green: 0.10, blue: 0.15),
                .dolphyBackground
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
    }
}

// MARK: - Accueil

struct HomeView: View {
    var body: some View {
        NavigationStack {
            ZStack {
                DolphyBackground()

                ScrollView {
                    VStack(spacing: 22) {
                        VStack(spacing: 7) {
                            Image(systemName: "wave.3.right")
                                .font(.system(size: 42, weight: .bold))
                                .foregroundStyle(.dolphyCyan)

                            Text("DOLPHY")
                                .font(.system(size: 34, weight: .black))
                                .tracking(5)
                                .foregroundStyle(.white)

                            Text("POCKET TOOL V2.0")
                                .font(.caption)
                                .tracking(3)
                                .foregroundStyle(.dolphyGreen)
                        }
                        .padding(.top, 35)

                        HStack(spacing: 12) {
                            StatusCard(
                                title: "Système",
                                value: "Prêt",
                                symbol: "checkmark.circle.fill"
                            )

                            StatusCard(
                                title: "Version",
                                value: "2.0",
                                symbol: "app.fill"
                            )
                        }

                        VStack(alignment: .leading, spacing: 14) {
                            Text("MES OUTILS")
                                .font(.headline)
                                .foregroundStyle(.dolphyCyan)

                            FeatureRow(
                                icon: "network",
                                title: "Réseau local",
                                subtitle: "Informations sur ta connexion"
                            )

                            FeatureRow(
                                icon: "dot.radiowaves.left.and.right",
                                title: "Bluetooth",
                                subtitle: "État du Bluetooth"
                            )

                            FeatureRow(
                                icon: "tv",
                                title: "Samsung Smart TV",
                                subtitle: "Espace de connexion TV"
                            )
                        }
                        .padding()
                        .background(.dolphyCard)
                        .clipShape(RoundedRectangle(cornerRadius: 22))

                        Text("ROBZTECH × VASKTECH")
                            .font(.caption2)
                            .tracking(2)
                            .foregroundStyle(.gray)
                            .padding(.bottom, 25)
                    }
                    .padding()
                }
            }
            .toolbar(.hidden, for: .navigationBar)
        }
    }
}

// MARK: - Cartes

struct StatusCard: View {
    let title: String
    let value: String
    let symbol: String

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: symbol)
                .font(.title2)
                .foregroundStyle(.dolphyGreen)

            Text(title)
                .font(.caption)
                .foregroundStyle(.gray)

            Text(value)
                .font(.title3.bold())
                .foregroundStyle(.white)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(.dolphyCard)
        .clipShape(RoundedRectangle(cornerRadius: 18))
    }
}

struct FeatureRow: View {
    let icon: String
    let title: String
    let subtitle: String

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(.dolphyCyan)
                .frame(width: 38)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .foregroundStyle(.white)
                    .fontWeight(.semibold)

                Text(subtitle)
                    .foregroundStyle(.gray)
                    .font(.caption)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .foregroundStyle(.gray)
                .font(.caption)
        }
    }
}

// MARK: - Outils

struct ToolsView: View {
    @StateObject private var torch = TorchManager()
    @StateObject private var bluetooth = BluetoothManager()
    @StateObject private var network = NetworkManager()

    var body: some View {
        NavigationStack {
            ZStack {
                DolphyBackground()

                ScrollView {
                    VStack(spacing: 16) {
                        Text("OUTILS DOLPHY")
                            .font(.title2.bold())
                            .foregroundStyle(.dolphyCyan)
                            .frame(maxWidth: .infinity, alignment: .leading)

                        ToolCard(
                            title: "Lampe torche",
                            subtitle: torch.isOn ? "Activée" : "Désactivée",
                            icon: "flashlight.on.fill",
                            color: .dolphyGreen
                        ) {
                            torch.toggle()
                        }

                        ToolCard(
                            title: "Bluetooth",
                            subtitle: bluetooth.status,
                            icon: "bluetooth",
                            color: .dolphyCyan
                        ) {}

                        ToolCard(
                            title: "Réseau",
                            subtitle: network.status,
                            icon: "wifi",
                            color: .dolphyGreen
                        ) {}

                        Text("Les outils affichent uniquement les informations accessibles à iOS.")
                            .font(.caption)
                            .foregroundStyle(.gray)
                            .multilineTextAlignment(.center)
                            .padding()
                    }
                    .padding()
                }
            }
            .navigationTitle("Outils")
        }
    }
}

struct ToolCard: View {
    let title: String
    let subtitle: String
    let icon: String
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 15) {
                Image(systemName: icon)
                    .font(.title)
                    .foregroundStyle(color)
                    .frame(width: 42)

                VStack(alignment: .leading, spacing: 5) {
                    Text(title)
                        .font(.headline)
                        .foregroundStyle(.white)

                    Text(subtitle)
                        .font(.caption)
                        .foregroundStyle(.gray)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .foregroundStyle(.gray)
            }
            .padding()
            .background(.dolphyCard)
            .clipShape(RoundedRectangle(cornerRadius: 18))
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Lampe torche

final class TorchManager: ObservableObject {
    @Published var isOn = false

    func toggle() {
        guard let device = AVCaptureDevice.default(for: .video),
              device.hasTorch else {
            return
        }

        do {
            try device.lockForConfiguration()

            if isOn {
                device.torchMode = .off
                isOn = false
            } else {
                try device.setTorchModeOn(level: 1.0)
                isOn = true
            }

            device.unlockForConfiguration()
        } catch {
            isOn = false
        }
    }

    deinit {
        if isOn {
            AVCaptureDevice.default(for: .video)?.torchMode = .off
        }
    }
}

// MARK: - Bluetooth

final class BluetoothManager: NSObject, ObservableObject, CBCentralManagerDelegate {
    @Published var status = "Vérification..."

    private var manager: CBCentralManager!

    override init() {
        super.init()
        manager = CBCentralManager(delegate: self, queue: .main)
    }

    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        switch central.state {
        case .poweredOn:
            status = "Activé"
        case .poweredOff:
            status = "Désactivé"
        case .unauthorized:
            status = "Non autorisé"
        case .unsupported:
            status = "Non disponible"
        case .resetting:
            status = "Redémarrage..."
        case .unknown:
            status = "Inconnu"
        @unknown default:
            status = "Inconnu"
        }
    }
}

// MARK: - Réseau

final class NetworkManager: ObservableObject {
    @Published var status = "Vérification..."

    private let monitor = NWPathMonitor()
    private let queue = DispatchQueue(label: "DolphyNetworkMonitor")

    init() {
        monitor.pathUpdateHandler = { [weak self] path in
            DispatchQueue.main.async {
                self?.status = path.status == .satisfied
                    ? "Connecté"
                    : "Non connecté"
            }
        }

        monitor.start(queue: queue)
    }

    deinit {
        monitor.cancel()
    }
}

// MARK: - Samsung TV

struct SamsungView: View {
    @State private var tvName = ""
    @State private var showInfo = false

    var body: some View {
        NavigationStack {
            ZStack {
                DolphyBackground()

                VStack(spacing: 22) {
                    Image(systemName: "tv")
                        .font(.system(size: 65))
                        .foregroundStyle(.dolphyCyan)

                    Text("SAMSUNG SMART TV")
                        .font(.title2.bold())
                        .foregroundStyle(.white)

                    Text("Connexion à ton téléviseur")
                        .foregroundStyle(.gray)

                    TextField("Nom du téléviseur", text: $tvName)
                        .padding()
                        .background(.dolphyCard)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                        .foregroundStyle(.white)

                    Button {
                        showInfo = true
                    } label: {
                        Label("Préparer la connexion", systemImage: "link")
                            .fontWeight(.bold)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(.dolphyCyan)
                            .foregroundStyle(.black)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                    }

                    Text("Le téléviseur et l'iPhone doivent être connectés au même réseau Wi-Fi.")
                        .font(.caption)
                        .foregroundStyle(.gray)
                        .multilineTextAlignment(.center)
                }
                .padding()
            }
            .navigationTitle("Samsung TV")
            .alert("Espace Samsung TV", isPresented: $showInfo) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("Cette version prépare l'écran de connexion. La détection et le contrôle du téléviseur ne sont pas encore activés.")
            }
        }
    }
}

// MARK: - Réglages

struct SettingsView: View {
    var body: some View {
        NavigationStack {
            ZStack {
                DolphyBackground()

                VStack(spacing: 20) {
                    Image(systemName: "gearshape.2.fill")
                        .font(.system(size: 55))
                        .foregroundStyle(.dolphyCyan)

                    Text("DOLPHY")
                        .font(.largeTitle.bold())
                        .tracking(4)
                        .foregroundStyle(.white)

                    Text("Pocket Tool V2.0")
                        .foregroundStyle(.dolphyGreen)

                    Divider()
                        .overlay(.gray)

                    Text("Développé par ROBZTECH")
                        .foregroundStyle(.white)

                    Text("Projet VASKTECH")
                        .foregroundStyle(.gray)

                    Text("Version 2.0")
                        .font(.caption)
                        .foregroundStyle(.gray)

                    Spacer()
                }
                .padding(.top, 50)
                .padding()
            }
            .navigationTitle("Réglages")
        }
    }
} 