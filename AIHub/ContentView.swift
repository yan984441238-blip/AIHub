import SwiftUI

struct ContentView: View {
    @StateObject private var siteStore = AISiteStore()
    @StateObject private var webStore = WebViewStore()
    @State private var showManageSheet = false
    @State private var showAddAlert = false
    @State private var newName = ""
    @State private var newURL = ""

    var body: some View {
        VStack(spacing: 0) {
            topBar
            Divider()
            ZStack {
                ForEach(siteStore.sites) { site in
                    WebViewWrapper(webView: webStore.webView(for: site))
                        .opacity(site.id == siteStore.selectedSiteID ? 1 : 0)
                        .allowsHitTesting(site.id == siteStore.selectedSiteID)
                }
            }
        }
        .sheet(isPresented: $showManageSheet) {
            ManageSitesView(siteStore: siteStore, showAddAlert: $showAddAlert)
        }
        .sheet(isPresented: $showAddAlert) {
            AddSiteView(name: $newName, url: $newURL) {
                if !newName.trimmingCharacters(in: .whitespaces).isEmpty &&
                   !newURL.trimmingCharacters(in: .whitespaces).isEmpty {
                    siteStore.addSite(name: newName, urlString: newURL)
                    newName = ""
                    newURL = ""
                }
                showAddAlert = false
            } onCancel: {
                showAddAlert = false
            }
        }
    }

    private var topBar: some View {
        HStack(spacing: 8) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(siteStore.sites) { site in
                        Button {
                            siteStore.selectedSiteID = site.id
                        } label: {
                            HStack(spacing: 4) {
                                Image(systemName: site.icon)
                                    .font(.caption)
                                Text(site.name)
                                    .font(.subheadline.weight(.medium))
                            }
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(site.id == siteStore.selectedSiteID ? Color.accentColor : Color(.secondarySystemBackground))
                            .foregroundColor(site.id == siteStore.selectedSiteID ? .white : .primary)
                            .cornerRadius(14)
                        }
                    }
                }
                .padding(.horizontal, 8)
            }

            HStack(spacing: 12) {
                Button { webStore.goBack(siteID: siteStore.selectedSiteID) } label: {
                    Image(systemName: "chevron.left")
                }
                Button { webStore.reload(siteID: siteStore.selectedSiteID) } label: {
                    Image(systemName: "arrow.clockwise")
                }
                Button { showAddAlert = true } label: {
                    Image(systemName: "plus.circle")
                }
                Button { showManageSheet = true } label: {
                    Image(systemName: "slider.horizontal.3")
                }
            }
            .padding(.trailing, 10)
            .font(.system(size: 16))
        }
        .padding(.vertical, 6)
        .background(Color(.systemBackground))
    }
}

struct AddSiteView: View {
    @Binding var name: String
    @Binding var url: String
    let onSave: () -> Void
    let onCancel: () -> Void

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("网站信息")) {
                    TextField("名称（如：Grok）", text: $name)
                    TextField("网址（如：https://grok.com）", text: $url)
                        .keyboardType(.URL)
                        .autocapitalization(.none)
                        .disableAutocorrection(true)
                }
            }
            .navigationTitle("添加 AI 网页")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消", action: onCancel)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("添加", action: onSave)
                }
            }
        }
    }
}

struct ManageSitesView: View {
    @ObservedObject var siteStore: AISiteStore
    @Binding var showAddAlert: Bool
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationView {
            List {
                ForEach(siteStore.sites) { site in
                    VStack(alignment: .leading, spacing: 2) {
                        Text(site.name).font(.headline)
                        Text(site.urlString).font(.caption).foregroundColor(.secondary)
                    }
                }
                .onDelete(perform: siteStore.deleteSites)
            }
            .navigationTitle("管理网页列表")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("关闭") { dismiss() }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("重置默认") { siteStore.resetDefaults() }
                }
            }
        }
    }
}
