"""Apply the approved labels/help while preserving existing line endings."""
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
changes = {
    'ui/+motifdemo/buildMainUI.m': [(
        "app.BatchLabel=uilabel(app.BatchGrid,'Text','Các bản sẽ chạy','FontSize',12,'FontColor',app.Muted);",
        """batchInfo=uigridlayout(app.BatchGrid,[2 2],'ColumnWidth',{'1x',26}, ...
    'RowHeight',{20,26},'RowSpacing',4,'ColumnSpacing',5, ...
    'Padding',[0 0 0 0],'BackgroundColor','white');
app.BatchLabel=uilabel(batchInfo,'Text','Các bản sẽ chạy','FontSize',12,'FontColor',app.Muted);
app.BatchLabel.Layout.Row=1;app.BatchLabel.Layout.Column=[1 2];
executionInfo=strjoin([ ...
    "Các mục được chọn chạy lần lượt theo thứ tự hiển thị: từ trái sang phải, rồi từ trên xuống dưới. Mục trước hoàn tất rồi mới bắt đầu mục tiếp theo."; ...
    ""; ...
    "Nếu Lặp > 1, chạy đủ các lần lặp của một mục trước khi chuyển sang mục kế tiếp."; ...
    ""; ...
    "Runtime đo riêng phần tính thuật toán. Khi lặp, kết quả hiển thị trung vị của các lần chạy. Khởi động MATLAB, nạp dữ liệu và vẽ giao diện được tách khỏi runtime."; ...
    ""; ...
    "Chạy tuần tự giúp giảm cạnh tranh tài nguyên giữa các thuật toán khi so sánh thời gian. Chạy song song không mặc nhiên làm sai cặp motif."; ...
    ""; ...
    "Tuần tự giữa các thuật toán không đồng nghĩa giới hạn MATLAB ở một luồng CPU. Ứng dụng hiện chưa ép giới hạn một luồng."],newline);
executionLabel=uilabel(batchInfo,'Text','Chạy tuần tự','FontWeight','bold', ...
    'FontColor',app.Ink,'Tag','batch-execution-label','Tooltip',char(executionInfo));
executionLabel.Layout.Row=2;executionLabel.Layout.Column=1;
executionHelp=uibutton(batchInfo,'Text','?','FontWeight','bold', ...
    'Tag','batch-execution-help','Tooltip','Giải thích thứ tự chạy và cách đo runtime', ...
    'ButtonPushedFcn',@(~,~)uialert(app.Figure,executionInfo,'Chạy batch tuần tự','Icon','info'));
executionHelp.Layout.Row=2;executionHelp.Layout.Column=2;""",
    )],
    'ui/MotifDemoApp.m': [(
        '                    app.MainGrid.RowHeight{4}=rows*34+4;',
        "                    % Keep the execution label/help visible for a one-row batch.\n"
        '                    app.MainGrid.RowHeight{4}=max(56,rows*34+4);',
    )],
    'ui/README.md': [(
        '   self-join/MASS V2/V3/V4 exhaustive. Bấm **?** cạnh từng bản để đọc giải thích.',
        '   self-join/MASS V2/V3/V4 exhaustive. Bấm **?** cạnh từng bản để đọc giải thích.\n'
        '   Cả hai chế độ batch đều ghi **Chạy tuần tự**: hoàn tất một mục (đủ số lần\n'
        '   lặp) rồi mới sang mục kế tiếp theo thứ tự hiển thị. Nút **?** cạnh nhãn\n'
        '   này giải thích thứ tự chạy, runtime/trung vị và việc tách thời gian\n'
        '   khởi động/nạp dữ liệu/vẽ UI. Tuần tự giữa các thuật toán không đồng\n'
        '   nghĩa ép MATLAB một luồng CPU; ứng dụng chưa áp dụng giới hạn đó.',
    )],
}

prepared = {}
for relative, edits in changes.items():
    raw = (ROOT / relative).read_bytes()
    newline = '\r\n' if b'\r\n' in raw else '\n'
    text = raw.decode('utf-8')
    for before, after in edits:
        before, after = before.replace('\n', newline), after.replace('\n', newline)
        if text.count(before) != 1:
            raise ValueError(f'Expected one edit site in {relative}')
        text = text.replace(before, after, 1)
    prepared[relative] = text.encode('utf-8')
for relative, raw in prepared.items():
    (ROOT / relative).write_bytes(raw)
print(f'BATCH_UI_FILES_UPDATED={len(prepared)}')
