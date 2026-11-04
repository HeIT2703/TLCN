# MATLAB MCP cho dự án motif

Cài server ngày **10/09/2026**; cập nhật MATLAB và kiểm tra lại ngày
**11/10/2026**.

## Cài đặt trên máy này

- Server chính thức của **MathWorks**: <https://github.com/matlab/matlab-mcp-server>.
- Bản phát hành: **v0.13.0**, Windows x64, 19.232.096 byte.
- Binary: `C:\Users\lamhu\.codex\tools\matlab-mcp-server\v0.13.0\matlab-mcp-server-windows-x64.exe`.
- SHA-256 đã khớp với digest trong metadata release GitHub:
  `4e065398cf86e9d1d4d3e30cec7faf6f16491ab08128da9a8336369166ad9917`.
- MATLAB hiện cấu hình: `C:\Program Files\MATLAB\R2025a`, bản
  25.1.0.2943329, cùng Signal Processing Toolbox 25.1. R2026a vẫn được giữ
  nhưng lần thử gần nhất báo giấy phép hết hạn.
- Cấu hình Codex: `C:\Users\lamhu\.codex\config.toml`, mục `mcp_servers.matlab`.
- Bản sao trước khi cài: `C:\Users\lamhu\.codex\config.toml.before-matlab-20260910-100757.bak`.
- Bản sao trước khi đổi MATLAB root:
  `C:\Users\lamhu\.codex\config.toml.before-matlab-r2025a-20261011-161705.bak`.

Server dùng phiên MATLAB riêng (`--matlab-session-mode=new`), khởi động khi
gọi tool đầu tiên, tại `D:\Learning\KLCN\Code`. Chế độ `nodesktop` cho phép
gọi `uifigure` và các cửa sổ đồ họa khi cần. Telemetry của server đã tắt.
Đã cấu hình `env_vars = ["WINDIR"]` theo hướng dẫn Windows của MathWorks;
timeout khởi tạo server 30 giây, mỗi tool 300 giây. Mọi cấu hình Codex khác
được đối chiếu bằng TOML và giữ nguyên, kể cả trường `args = []` của node_repl.

Nguồn hướng dẫn:

- [README MathWorks tại release](https://github.com/matlab/matlab-mcp-server/tree/v0.13.0#codex).
- [Release chính thức](https://github.com/matlab/matlab-mcp-server/releases/tag/v0.13.0).
- [Tài liệu MCP của OpenAI](https://developers.openai.com/codex/mcp/).
- [Tài liệu cấu hình MCP đã đối chiếu khi cập nhật](https://learn.chatgpt.com/docs/extend/mcp?surface=cli).

## Kiểm tra R2025a ngày 11/10/2026

Trong `mcp_servers.matlab.args`, đã đổi duy nhất `--matlab-root` từ R2026a
sang `C:\Program Files\MATLAB\R2025a`. Đối chiếu cấu hình bằng TOML xác nhận
mọi trường khác giữ nguyên.

Client `D:\Downloads\MATLAB\verify_matlab_mcp.py` đọc cấu hình hiện tại,
khởi chạy một server riêng rồi thực hiện `initialize`, initialized,
`tools/list` và `evaluate_matlab_code`. Kết quả xác nhận release `2025a`,
chạy được dct và in `MCP_R2025A_PASS=1`. Có đủ năm tool trong catalog.
Client hoàn tất với exit code 0; server riêng cũng trả mã 0 sau khi đóng
stdin. Báo cáo: [matlab_mcp_r2025a.json](../results/matlab_mcp_r2025a.json).

Kiểm tra này xác nhận cấu hình mới hoạt động qua client độc lập. Server
đã nạp trong phiên Codex đang mở vẫn dùng root cũ: cần khởi động lại kết
nối MCP hoặc mở lại Codex để nhận root R2025a. Chưa khẳng định tool trong
kết nối Codex hiện tại đã đổi phiên MATLAB.

19 unit tests và smoke UI/worker/dataset/hủy tác vụ cũng đã đạt khi chạy
trực tiếp bằng MATLAB R2025a; xem [báo cáo UI](UI_STOMP_VERIFICATION.md).
Không coi các kết quả CLI đó là kiểm chứng các tool MCP chưa được gọi.

## Lịch sử kiểm tra R2026a ngày 10/09/2026

1. Binary trả về đúng `v0.13.0`; `codex mcp get matlab` nhận server enabled.
2. Một client kiểm tra cục bộ thực hiện MCP `initialize`, thông báo initialized
   và `tools/list` qua stdio thành công. Có 5 tool: `evaluate_matlab_code`,
   `run_matlab_file`, `run_matlab_test_file`, `check_matlab_code`,
   `detect_matlab_toolboxes`.
3. `evaluate_matlab_code` trả về MATLAB release `2026a`, đúng working folder,
   và `UI_SMOKE_PASS=1` sau khi tạo `uifigure` + `uigridlayout` + `uiaxes`,
   vẽ đường tín hiệu, `drawnow`, rồi đóng cửa sổ thử.
4. `run_matlab_file` chạy được diagnostic các hàm nguồn; kết quả được ghi
   trong [đề xuất UI](UI_PROPOSAL.md). Diagnostic cố ý bắt lỗi từng trường hợp
   để kiểm tra khả năng tích hợp; không phải toàn bộ thuật toán đều chạy được.
5. `check_matlab_code` kiểm tra script diagnostic và trả `code_issues: []`.

Trong đợt kiểm tra này, hai tool liệt kê toolbox và chạy unit test đã có
schema trong catalog nhưng chưa gọi qua MCP. Việc cài lúc đó chưa xác nhận
tool MATLAB được nạp động vào phiên Codex đang mở.

Client thử đã đóng kết nối sau các lời gọi; server log ghi hoàn tất cả ba
tool và bắt đầu shutdown, không có lỗi tool. Tiến trình server trả mã 1 khi
đóng stdin sau khi đã chạy MATLAB; nguyên nhân mã thoát này chưa được xác định.
Phiên MATLAB riêng đã kết thúc. Không coi đây là bằng chứng mọi hành vi
lifecycle của server đã được kiểm chứng.

## Dùng trong quá trình phát triển UI

- Dùng MCP để chạy mã MATLAB, kiểm tra lỗi tĩnh, chạy test và kiểm tra đồ họa.
- Đo runtime thuật toán bằng bộ đếm trong MATLAB. Không đưa thời gian MCP,
  khởi động MATLAB, nạp dataset hoặc vẽ UI vào runtime thuật toán.
- Không gọi `restoredefaultpath` trong phiên MCP: lệnh này loại các hàm
  giao tiếp server khỏi path. Thêm/gỡ đúng các thư mục tích hợp cần dùng.
- Cài MCP không tạo runtime cho người dùng cuối. Ứng dụng demo sẽ chạy bằng
  MATLAB trên máy; yêu cầu đóng gói MATLAB Runtime, nếu có, là công việc riêng.

Không sửa file nghiên cứu gốc để cài server. Đợt đầu đã đối chiếu SHA-256
của 57 file gốc dưới `src/`. Đợt 11/10/2026 đối chiếu 81 file src hiện có
và 11 adapter: tất cả khớp; xem
[stomp_source_integrity.json](../results/stomp_source_integrity.json).
