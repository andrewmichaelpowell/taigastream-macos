//  Taiga Stream (macOS)
//  github.com/andrewmichaelpowell

import AppKit
import Foundation
import SwiftUI

struct FaviconView: View {
	let station: RadioStation
	var fallbackSystemImage = "antenna.radiowaves.left.and.right"
	@Environment(\.displayScale) private var displayScale
	@State private var favicon: NSImage? = nil
	@State private var faviconNeedsBackground = false
	@State private var faviconNeedsInset = false
	@State private var faviconLoadFailed = false

	private static let iconSide: CGFloat = 36

	private var isSavedWithoutFavicon: Bool {
		!station.url.isEmpty
			&& (faviconLoadFailed || URL(string: station.faviconUrl) == nil
				|| station.faviconUrl.isEmpty)
	}

	var body: some View {
		Group {
			if let favicon {
				let contentSide =
					faviconNeedsInset
					? Self.iconSide * StreamInfo.transparentIconInset
					: Self.iconSide
				Image(nsImage: favicon)
					.interpolation(.high)
					.resizable()
					.aspectRatio(contentMode: .fit)
					.frame(width: contentSide, height: contentSide)
					.frame(width: Self.iconSide, height: Self.iconSide)
					.background(
						faviconNeedsBackground ? Color.white : Color.clear
					)
			} else if isSavedWithoutFavicon,
				let appIcon = StreamInfo.shared.appIcon(
					pointSize: Self.iconSide,
					scale: displayScale
				)
			{
				Image(nsImage: appIcon)
					.interpolation(.high)
					.resizable()
					.aspectRatio(contentMode: .fit)
			} else {
				Image(systemName: fallbackSystemImage)
					.resizable()
					.aspectRatio(contentMode: .fit)
					.foregroundColor(
						station.url.isEmpty
							? Color.slot : .primary
					)
			}
		}
		.frame(width: Self.iconSide, height: Self.iconSide)
		.clipShape(RoundedRectangle(cornerRadius: 6))
		.onAppear {
			loadFavicon()
		}
		.onChange(of: station.faviconUrl) { loadFavicon() }
		.onChange(of: displayScale) { loadFavicon() }
	}

	private func loadFavicon() {
		faviconLoadFailed = false
		guard !station.faviconUrl.isEmpty,
			let url = URL(string: station.faviconUrl)
		else {
			favicon = nil
			faviconNeedsBackground = false
			faviconNeedsInset = false
			return
		}
		let targetScale = displayScale
		let targetSide = Self.iconSide
		URLSession.shared.dataTask(with: url) { data, _, _ in
			if let data, let image = NSImage(data: data) {
				let treatment = StreamInfo.faviconTreatment(for: image)
				let renderSide =
					treatment.needsInset
					? targetSide * StreamInfo.transparentIconInset : targetSide
				let downsampled = StreamInfo.downsampledImage(
					from: image,
					maxPointSize: renderSide,
					scale: targetScale
				)
				DispatchQueue.main.async {
					favicon = downsampled
					faviconNeedsBackground = treatment.needsBackground
					faviconNeedsInset = treatment.needsInset
				}
			} else {
				DispatchQueue.main.async { faviconLoadFailed = true }
			}
		}.resume()
	}
}
