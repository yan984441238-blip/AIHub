import SwiftUI

struct ContentView: View {
    @StateObject private var siteStore = AISiteStore()
    @StateObject private var webStore = WebViewStore()
    @State private var showSitePicker = false
    @State private var showManageSheet = false
    @State private var showAddAlert = false
    @State private var newName = ""
    @State private var newURL = ""

    private var currentSite: AISite {
        siteStore.sites.first(where: { $0.id == siteStore.selectedSiteID }) ?? siteStore.sites[0]
    }

    var body: some View {
        VStack(spacing: 0) {
            topBar
            Divider()
            ZStack(alignment: .top) {
                ForEach(siteStore.sites) { site in
                    WebViewWrapper(webView: webStore.webView(for: site))
                        .opacity(site.id == siteStore.selectedSiteID ? 1 : 0)
                        .allowsHitTesting(site.id == siteStore.selectedSiteID)
                }

                if showSitePicker {
                    Color.black.opacity(0.25)
                        .ignoresSafeArea()
                        .onTapGesture {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                showSitePicker = false
                            }
                        }

                    sitePickerGrid
                        .transition(.move(edge: .top).combined(with: .opacity))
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
            Button {
                withAnimation(.easeInOut(duration: 0.2)) {
                    showSitePicker.toggle()
                }
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: currentSite.icon)
                        .font(.caption)
                    Text(currentSite.name)
                        .font(.subheadline.weight(.semibold))
                    Image(systemName: showSitePicker ? "chevron.up" : "chevron.down")
                        .font(.caption2)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(Color.accentColor)
                .foregroundColor(.white)
                .cornerRadius(14)
            }
            .padding(.leading, 10)

            Spacer()

            HStack(spacing: 14) {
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
            .padding(.trailing, 12)
            .font(.system(size: 16))
        }
        .padding(.vertical, 6)
        .background(Color(.systemBackground))
    }

    private var sitePickerGrid: some View {
        let columns = [GridItem(.adaptive(minimum: 95), spacing: 10)]
        return LazyVGrid(columns: columns, spacing: 10) {
            ForEach(siteStore.sites) { site in
                Button {
                    siteStore.selectedSiteID = site.id
                    withAnimation(.easeInOut(duration: 0.2)) {
                        showSitePicker = false
                    }
                } label: {
                    VStack(spacing: 6) {
                        Image(systemName: site.icon)
                            .font(.system(size: 18))
                        Text(site.name)
                            .font(.caption.weight(.medium))
                            .lineLimit(1)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(site.id == siteStore.selectedSiteID ? Color.accentColor : Color(.secondarySystemBackground))
                    .foregroundColor(site.id == siteStore.selectedSiteID ? .white : .primary)
                    .cornerRadius(12)
                }
            }
        }
        .padding(12)
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.15), radius: 10, x: 0, y: 4)
        .padding(.horizontal, 10)
        .padding(.top, 8)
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
