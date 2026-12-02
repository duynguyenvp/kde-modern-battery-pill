# Modern Battery Pill (KDE Plasma 6 Widget)

[English](README_en.md) | **Tiếng Việt**

Widget hiển thị pin dạng viên thuốc hiện đại cho KDE Plasma 6 với thông số công suất (W), sức khỏe pin, chu kỳ sạc và chuyển đổi nhanh Power Profile.

## Ảnh chụp màn hình / Screenshots

![Modern Battery Pill Screenshot](screenshot/battery-pill.png)

| Di chuột / Hover | Chi tiết / Popup |
| :---: | :---: |
| ![Modern Battery Pill Hover](screenshot/battery-pill_hover.png) | ![Modern Battery Pill Popup](screenshot/battery-pill_click.png) |

## Tính năng chính / Features

- **Thanh pin dạng viên thuốc (Modern Battery Pill):**
  - Hiển thị mức pin trực quan với hiệu ứng chuyển động mượt mà; hỗ trợ chọn vị trí hiển thị % pin (**bên trong**, **phía trước** hoặc **phía sau** thanh pin).
  - Tùy chỉnh linh hoạt: bật/tắt ký hiệu `%`, núm đầu cực pin, tự động co giãn độ rộng theo nội dung hoặc cố định kích thước, chiều cao, bo góc và độ dày viền.
  - **Hỗ trợ thanh taskbar dọc (Vertical Panel):** tự động chuyển sang bố cục viên pin đứng gọn gàng (mức pin tăng từ dưới lên, hỗ trợ vị trí `%` bên trong / phía trên / phía dưới) và tự co cỡ chữ vừa chiều rộng panel.
- **Biểu tượng sạc & cắm nguồn tùy biến (Charging & AC Plugged Icons):**
  - Tách riêng icon cho trạng thái **đang sạc** và **đang cắm nguồn AC** (mặc định dùng icon SVG [`icons/plug-horizontal.svg`](icons/plug-horizontal.svg) giữ nguyên màu gốc).
  - Hỗ trợ preset có sẵn, tên KDE icon theme, ký tự/emoji, hoặc chọn file ảnh/vector tùy chỉnh (`SVG`, `PNG`, `WebP`, `ICO`...) kèm tùy chọn nhuộm màu icon theo màu chữ.
- **Tùy chỉnh kiểu chữ & màu sắc (Typography & Colors):**
  - Tùy chỉnh font chữ, cỡ chữ, độ đậm (`300`–`800`), in nghiêng và viền bóng chữ để tăng độ tương phản.
  - Cấu hình màu riêng cho từng trạng thái (bình thường, đang sạc/AC, pin yếu kèm ngưỡng cảnh báo %), màu nền thanh pin, màu viền và màu chữ.
- **Thông số pin chi tiết & Power Profiles:**
  - Popup hiển thị trạng thái nguồn (phân biệt rõ **Đã đầy** và **Ngưng sạc**), công suất sạc/tiêu thụ (`W`), thời gian ước tính tới đầy/còn lại, sức khỏe pin (`%`), dung lượng (`Wh`), số chu kỳ sạc và điện áp (`V`).
  - Tích hợp chuyển đổi nhanh chế độ hiệu năng (**Power Saver** / **Balanced** / **Performance**) trực tiếp qua D-Bus (`UPower` / `power-profiles-daemon`).
- **Quản lý nguồn tích hợp (Power Management — AC & Battery):**
  - Có sẵn cả trong **Popup** (mở rộng nhanh bằng nút icon cờ lê cạnh *Power Profile*) lẫn trang **Power Management** riêng trong cửa sổ cấu hình widget.
  - 2 tab riêng biệt cho **Cắm sạc (On AC)** và **Dùng pin (On Battery)**, đồng bộ trực tiếp 2 chiều với KDE PowerDevil (`~/.config/powerdevilrc`) cho 3 thiết lập: **Khi gập nắp máy**, **Khi bấm nút nguồn**, và **Thời gian tắt màn hình**.
  - **Tùy chọn gập nắp độc quyền của widget — Khóa & tắt màn hình (máy vẫn chạy):** đặt PowerDevil về `Do nothing` và tự động chạy một `systemd --user` service gọn nhẹ (không cần `sudo`, 0% CPU) lắng nghe sự kiện nắp máy từ `UPower` để khóa màn hình và tắt màn (`kscreen-doctor --dpms off`) ngay khi gập nắp mà không ảnh hưởng phím tắt khóa màn hình (`Super + L`). Tự động dọn sạch service khi tắt tùy chọn hoặc khi chạy `./uninstall.sh`.
- **Song ngữ Anh / Việt (English & Vietnamese):**
  - Mặc định tự động nhận diện ngôn ngữ hệ điều hành, tự động fallback sang tiếng Anh nếu hệ điều hành dùng ngôn ngữ khác.
  - Có thể chọn thủ công Tiếng Việt hoặc English trong phần cài đặt.

## Cài đặt / Cập nhật / Gỡ bỏ

```bash
# Cài đặt lần đầu
./install.sh

# Cập nhật sau khi chỉnh sửa source (tự động khởi động lại Plasma Shell)
./update.sh

# Gỡ bỏ hoàn toàn widget và cấu hình đã lưu
./uninstall.sh
```

Hoặc dùng trực tiếp `kpackagetool6`:

```bash
kpackagetool6 --type Plasma/Applet --install .
kpackagetool6 --type Plasma/Applet --upgrade .
kpackagetool6 --type Plasma/Applet --remove com.duy.batterypill
```

## Ghi công & Giấy phép / Credits & Licenses

- **Widget License:** Copyright (C) 2026 [duynguyenvp](https://github.com/duynguyenvp) — [GNU General Public License v3.0 or later (GPL-3.0-or-later)](LICENSE).
- **Repository:** [github.com/duynguyenvp/kde-modern-battery-pill](https://github.com/duynguyenvp/kde-modern-battery-pill)
