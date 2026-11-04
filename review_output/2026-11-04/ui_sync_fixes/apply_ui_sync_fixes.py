"""Apply the approved UI fixes while retaining each existing file's newlines."""
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
OUT = Path(__file__).resolve().parent

edits = {
    'tools/refresh_public_catalogs.py': [
        (
            '\n\ndef main():',
            '''

# Match provenance paths: other historical copies remain source-only.
INTEGRATED_MOMP_HELPERS = frozenset({
    'src/MOMP/ktip_v1.m',
    'src/MOMP/github_699300b/ktip_v2.m',
    'src/MOMP/mpx_v2.m',
    'src/MOMP/paa.m',
})


def main():''',
        ),
        (
            "        if group=='MOMP' and name.startswith('momp'):",
            "        if p in INTEGRATED_MOMP_HELPERS:\n"
            "            status='Có bản tích hợp dùng trong MOMP · hàm hỗ trợ, không chạy độc lập'\n"
            "        elif group=='MOMP' and name.startswith('momp'):",
        ),
    ],
    'ui/MotifDemoApp.m': [
        (
            "            app.ExportButton.Enable='off';app.OverviewName.Text='Chưa chạy';\n"
            "            app.createCards();app.updateNavigation();",
            "            app.ExportButton.Enable='off';app.OverviewName.Text='Chưa chạy';\n"
            "            % Completion/export messages belong to the results being cleared.\n"
            "            app.Status.Text='Chưa chạy · lựa chọn hiện tại chưa có kết quả';\n"
            "            app.createCards();app.updateNavigation();",
        ),
    ],
    'ui/tests/smoke_imports.m': [
        ('function smoke_imports\n', 'function smoke_imports(out)\n'),
        (
            "root=fileparts(fileparts(fileparts(mfilename('fullpath'))));addpath(root);\n",
            "root=fileparts(fileparts(fileparts(mfilename('fullpath'))));addpath(root);\n"
            "% An explicit output folder keeps verification from replacing report images.\n"
            "if nargin<1,out=fullfile(root,'docs','images');end\n"
            "if ~isfolder(out),mkdir(out);end\n",
        ),
        (
            "out=fullfile(root,'docs/images');exportapp(app.Figure,fullfile(out,'momp-ecg-demo.png'));",
            "exportapp(app.Figure,fullfile(out,'momp-ecg-demo.png'));",
        ),
        (
            'assert(size(sources.Data,1)==38 && size(datasets.Data,1)==5);',
            "catalog=jsondecode(fileread(fullfile(root,'SOURCE_CATALOG.json')));\n"
            "manifest=jsondecode(fileread(fullfile(root,'SOURCES.json')));\n"
            "assert(size(sources.Data,1)==numel(catalog.sources) && ...\n"
            "    size(datasets.Data,1)==numel(manifest.dataset_collections));\n"
            "rows=catalog.sources;if iscell(rows),rows=[rows{:}];end\n"
            "sourcePaths=string({rows.path});\n"
            "requiredPaths=[app.Catalog([app.Catalog.enabled]).file];\n"
            "assert(all(ismember(requiredPaths,sourcePaths)),'A runnable source is missing.');\n"
            "policy=jsondecode(fileread(fullfile(root,'tools','excluded_variants.json')));\n"
            "assert(~any(ismember(string(policy.paths),sourcePaths)),'An excluded variant returned.');",
        ),
    ],
    'ui/tests/run_checks.m': [
        (
            "    fullfile(root,'ui','tests','testAlgorithmHelp.m'), ...\n",
            "    fullfile(root,'ui','tests','testAlgorithmHelp.m'), ...\n"
            "    fullfile(root,'ui','tests','testUIState.m'), ...\n",
        ),
    ],
    'ui/README.md': [
        (
            'dataset/m/bản mã hoặc chạy mới dọn popup cũ.\n',
            'dataset/m/bản mã hoặc chạy mới dọn popup cũ. Đổi chế độ, bản mã, m\n'
            'hoặc lựa chọn batch cũng xóa kết quả, khóa Xuất CSV và đặt trạng thái\n'
            'về **Chưa chạy**; thông báo hoàn tất/xuất của lượt cũ không còn hiển thị.\n',
        ),
        (
            'lựa chọn chạy. Xuất CSV giữ số liệu; result MAT\n',
            'lựa chọn chạy. Bốn nguồn helper `ktip_v1`, `ktip_v2`, `mpx_v2` và `paa`\n'
            'có bản tích hợp dùng trong MOMP được ghi nhãn riêng là hàm hỗ trợ, không\n'
            'chạy độc lập; các bản helper lịch sử khác giữ trạng thái nguồn tham khảo.\n'
            'Xuất CSV giữ số liệu; result MAT\n',
        ),
        (
            'Smoke UI xuất ảnh trong docs/images. Ảnh cửa sổ native 1180×780 của bản\n',
            'Smoke UI mặc định xuất ảnh trong docs/images. Riêng `smoke_imports(out)`\n'
            'nhận thư mục ảnh tùy chọn để kiểm tra mà không ghi đè ảnh báo cáo cũ.\n'
            'Ảnh cửa sổ native 1180×780 của bản\n',
        ),
    ],
}

# Validate every edit before writing any existing file.
prepared = {}
for relative, replacements in edits.items():
    original = (ROOT / relative).read_bytes()
    newline = '\r\n' if b'\r\n' in original else '\n'
    text = original.decode('utf-8')
    for before, after in replacements:
        before, after = before.replace('\n', newline), after.replace('\n', newline)
        if text.count(before) != 1:
            raise ValueError(f'Expected one edit site in {relative}: {before!r}')
        text = text.replace(before, after, 1)
    prepared[relative] = text.encode('utf-8')

for relative, data in prepared.items():
    (ROOT / relative).write_bytes(data)
(OUT / 'applied_edits.json').write_text(
    json.dumps({'files': list(prepared), 'existing_newlines_preserved': True}, indent=2),
    encoding='utf-8',
)
print(f'APPROVED_UI_EDITS={len(prepared)}')
