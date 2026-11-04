# Thực nghiệm cho Chương 4 – 5 (tiểu luận MOMP)

Thư mục này chứa toàn bộ kịch bản, số liệu và hình dùng trong Chương 4 và Chương 5.
Mã thuật toán vẫn là bản tích hợp trong `ui/integrations/` (gọi qua `motifdemo.runAlgorithm`),
nên kết quả khớp với chương trình MOMP Lab.

## Chạy lại (MATLAB R2025a, tại thư mục này)

| Bước | Lệnh | Thời gian (máy i5-12500H) | Kết quả |
|---|---|---|---|
| 1 | `run_experiments` | ~70 phút | `results/E1.mat` … `E6.mat` |
| 2 | `run_repeats` | ~20 phút | `results/REPEATS.mat` (trung vị MOMP/MPX) |
| 3 | `mp_distribution` | ~1 phút | `results/MPDIST.mat`, `figures/fig_mp_distribution.png` |
| 4 | `export_results; plot_figures` | ~1 phút | `results/summary.json`, `*.csv`, `figures/*.png` |
| 5 | `capture_thesis; capture_fix` | ~5 phút | ảnh giao diện `figures/ui_*.png` |
| 6 | `run_tests_report` | ~30 giây | `results/tests.json` (19/19 đạt ngày 13/10/2026) |

`run_experiments` bỏ qua thí nghiệm đã có file kết quả; xóa `results/E*.mat` để đo lại.
Lần chạy đầu của E1 dừng vì MASS V2 báo lỗi số học trên Stator Winding; các lần đo đã xong
được lấy lại từ log (`results/E1_from_log.json`, `results_log_run1.txt`), khoảng cách được
tính lại chính xác từ cặp (i, j).

## Các thí nghiệm

- **E1** – 6 thuật toán × 10 bộ dữ liệu, n = 32.768.
- **E2** – thời gian theo n (8.192 → 262.144), random walk và EEG CinC, m = 1024.
- **E3** – ảnh hưởng của m (128 → 4096), EEG CinC, n = 65.536.
- **E4** – ảnh hưởng của nhiễu (0 → 1·σ), EEG CinC, n = 65.536, m = 1024.
- **E5** – hai trường hợp xấu: nhiễu trắng, sin + nhiễu.
- **E6** – hội tụ best-so-far (tính anytime).

Thuật toán: `momp_v9` (MOMP), `mpx` (MPX trên toàn chuỗi = MOMP không cắt tỉa),
`stomp`, `scrimpp` (SCRIMP++), `stamp`, `mass_v2` (MASS vét cạn).
Hai mốc `mpx` và `scrimpp` không có trên giao diện; chúng được gọi qua `bench_custom.m`
với cùng tiền xử lý và kiểm tra kết quả như `runAlgorithm`.
