# -*- coding: utf-8 -*-
"""Nguồn gốc số liệu của từng bảng/hình Chương 4-5: file kết quả và script MATLAB đã tạo ra nó.

Khóa là khóa dùng trong c.table(...) / c.figure(...). Ctx tự ghép chuỗi này vào phần
"(Nguồn: ...)" của chú thích; bảng tra cứu ở mục 5.10.4 cũng đọc từ đây.
Các bảng/hình không có số liệu đo (sơ đồ, quy ước, phân tích mã) không có khóa ở đây.
"""

TAB = {
    'env': ('results/env.txt', 'write_env.m'),
    'canon': ('results/ex_canonical_samples.csv', 'ex_canonical.m'),
    'mass': ('results/summary_exp0_mass.csv', 'exp0_mass_versions.m, summarize_results.m'),
    'stampvar': ('results/summary_exp9_stamp_variants.csv', 'exp9_stamp_variants.m, summarize_results.m'),
    'mompver': ('results/summary_exp8_momp_versions.csv', 'exp8_momp_versions.m, summarize_results.m'),
    'lbex': ('results/ex_canonical.csv', 'ex_canonical.m'),
    'units': ('results/test_units.csv', 'test_units.m'),
    'lbmp': ('results/test_lbmp.csv', 'test_lbmp.m'),
    'lbmpstar': ('results/test_lbmp_star.csv', 'test_lbmp_star.m'),
    'correct': ('results/test_correctness.csv', 'test_correctness.m'),
    'rounds': ('results/illus_rounds.csv', 'illus_momp_trace.m'),
    'star': ('results/exp7_datasets.csv', 'exp7_real.m'),
    'overhead': ('results/summary_exp6_overhead.csv', 'exp6_anytime.m, summarize_results.m'),
    'bftime': ('results/bf_reference.csv', 'bf_reference.m'),
    'exp1': ('results/exp1_correctness.csv', 'bf_reference.m, summarize_results.m'),
    'time_n': ('results/summary_exp2_n.csv', 'exp2_n.m, summarize_results.m'),
    'eogscale': ('results/summary_exp2e_n.csv', 'exp_eog50.m, summarize_results.m'),
    'time_m': ('results/summary_exp3_m.csv', 'exp3_m.m, summarize_results.m'),
    'dsr': ('results/exp3_dsr_ablation.csv', 'exp3_m.m'),
    'noise': ('results/summary_exp4_noise.csv', 'exp4_noise.m, summarize_results.m'),
    'anytime': ('results/summary_exp6_anytime.csv', 'exp2_n.m, summarize_results.m'),
    'real': ('results/summary_exp7_real.csv', 'exp7_real.m, summarize_results.m'),
    'mpstats': ('results/exp7_mp_stats.csv', 'exp7_mp_stats.m'),
    'tn8': ('results/exp10_engine.csv, exp10_recompute.csv', 'exp10_streaming.m'),
    'summary': ('results/summary_*.csv, exp10_engine.csv', 'summarize_results.m'),
}

FIG = {
    'eogpair': ('results/logs/ex_canonical.mat', 'ex_canonical.m'),
    'dprofile': ('results/logs/ex_canonical.mat', 'ex_canonical.m'),
    'paa': ('results/logs/ex_canonical.mat', 'ex_canonical.m'),
    'masserr': ('results/exp0_mass_versions.csv', 'exp0_mass_versions.m'),
    'mompver': ('results/summary_exp8_momp_versions.csv', 'exp8_momp_versions.m'),
    'ktipcmp': ('results/ex_canonical.csv', 'ex_canonical.m'),
    'lbex': ('results/logs/ex_canonical.mat', 'ex_canonical.m'),
    'lbmp': ('results/logs/lbmp_profiles.mat, test_lbmp.csv', 'test_lbmp.m'),
    'illus_series': ('results/logs/illus/EOG50_m512.mat', 'illus_momp_trace.m'),
    'illus_rounds': ('results/logs/illus/EOG50_m512.mat', 'illus_momp_trace.m'),
    'ui_main': ('results/ui_capture.csv', 'capture_ui.m'),
    'ui_table': ('results/ui_capture.csv', 'capture_ui.m'),
    'ui_detail': ('results/ui_capture.csv', 'capture_ui.m'),
    'ui_stream': ('results/ui_capture.csv', 'capture_ui.m'),
    'thumbs': ('results/bf_reference.csv', 'bf_reference.m'),
    'time_n': ('results/summary_exp2_n.csv', 'exp2_n.m'),
    'prune_n': ('results/summary_exp2_n.csv', 'exp2_n.m'),
    'eogscale': ('results/summary_exp2e_n.csv, summary_exp3e_m.csv', 'exp_eog50.m'),
    'time_m': ('results/summary_exp3_m.csv, exp3_dsr_ablation.csv', 'exp3_m.m'),
    'noise': ('results/summary_exp4_noise.csv', 'exp4_noise.m'),
    'dist': ('results/logs/exp4/distributions.mat', 'exp4_noise.m'),
    'cost': ('results/exp5_cost_model.csv', 'summarize_results.m'),
    'anytime': ('results/logs/exp2/*.mat', 'exp2_n.m'),
    'real': ('results/summary_exp7_real.csv, exp7_datasets.csv', 'exp7_real.m'),
    'real_motifs': ('results/summary_exp7_real.csv', 'exp7_real.m'),
    'tn8': ('results/exp10_engine.csv, exp10_recompute.csv, exp10_ui.csv', 'exp10_streaming.m'),
}


def source(kind, key, default='Nhóm thực hiện'):
    """Chuỗi nguồn cho chú thích: 'Nhóm thực hiện; số liệu: <file> (<script>)'."""
    d = (TAB if kind == 'TAB' else FIG).get(key)
    if not d:
        return default
    return f'{default}; số liệu: {d[0]}, tạo bởi {d[1]}'
