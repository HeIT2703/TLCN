# -*- coding: utf-8 -*-
"""Nguồn gốc số liệu của từng bảng/hình Chương 4-5: file kết quả và script MATLAB đã tạo ra nó.

Khóa là khóa dùng trong c.table(...) / c.figure(...). Ctx tự ghép chuỗi này vào phần
"(Nguồn: ...)" của chú thích; bảng tra cứu ở mục 5.10.4 cũng đọc từ đây.
Các bảng/hình không có số liệu đo (sơ đồ, quy ước, phân tích mã) không có khóa ở đây.
"""

TAB = {
    'env': ('results_v3/env.txt', 'write_env.m'),
    'canon': ('results_v3/ex_canonical_samples.csv', 'ex_canonical.m'),
    'mass': ('results_v3/summary_exp0_mass_grid.csv', 'exp0_mass_versions.m, summarize_v4.py'),
    'stampvar': ('results_v3/summary_exp14_grid.csv', 'exp14_grid.m, summarize_v4.py'),
    'stompbf': ('results_v3/summary_exp14_grid.csv', 'exp14_grid.m, summarize_v4.py'),
    'bfcost': ('results_v3/bf_ref_v4.csv, bf_ref_v4_recheck.csv', 'bf_ref_v4.m, bf_recheck_n18.m'),
    'gridcheck': ('results_v3/summary_exp14_grid.csv, bf_ref_v4.csv', 'exp14_grid.m, bf_ref_v4.m, summarize_v4.py'),
    'gridtime': ('results_v3/summary_exp14_grid.csv', 'exp14_grid.m, summarize_v4.py'),
    'gridspeed': ('results_v3/summary_exp14_grid.csv', 'exp14_grid.m, summarize_v4.py'),
    'mompver': ('results_v3/summary_exp8_momp_versions.csv', 'exp8_momp_versions.m, summarize_results.m'),
    'lbex': ('results_v3/ex_canonical.csv', 'ex_canonical.m'),
    'units': ('results_v3/test_units.csv', 'test_units.m'),
    'lbmp': ('results_v3/test_lbmp.csv', 'test_lbmp.m'),
    'lbmpstar': ('results_v3/test_lbmp_star.csv', 'test_lbmp_star.m'),
    'correct': ('results_v3/test_correctness.csv', 'test_correctness.m'),
    'rounds': ('results_v3/illus_rounds.csv', 'illus_momp_trace.m'),
    'star': ('results_v3/exp7_datasets.csv', 'exp7_real.m'),
    'overhead': ('results_v3/summary_exp6_overhead.csv', 'exp6_anytime.m, summarize_results.m'),
    'bftime': ('results_v3/bf_reference.csv', 'bf_reference.m'),
    'exp1': ('results_v3/v4_accuracy.csv, bf_ref_v4.csv', 'bench_config.m, bf_ref_v4.m, summarize_v4.py'),
    'time_n': ('results_v3/summary_exp2_n.csv', 'exp2_n.m, summarize_results.m'),
    'eogscale': ('results_v3/summary_exp2e_n.csv', 'exp_eog50.m, summarize_results.m'),
    'time_m': ('results_v3/summary_exp3_m.csv', 'exp3_m.m, summarize_results.m'),
    'dsr': ('results_v3/exp3_dsr_ablation.csv', 'exp3_m.m'),
    'noise': ('results_v3/summary_exp4_noise.csv', 'exp4_noise.m, summarize_results.m'),
    'anytime': ('results_v3/summary_exp6_anytime.csv', 'exp2_n.m, summarize_results.m'),
    'real': ('results_v3/summary_exp7_real.csv', 'exp7_real.m, summarize_results.m'),
    'mpstats': ('results_v3/exp7_mp_stats.csv', 'exp7_mp_stats.m'),
    'tn8': ('results_v3/exp10_engine.csv, exp10_recompute.csv', 'exp10_streaming.m'),
    'summary': ('results_v3/summary_*.csv, v4_accuracy.csv, exp10_engine.csv', 'summarize_results.m, summarize_v4.py'),
    'gpu_n': ('results_v3/v4_time.csv, bf_ref_v4.csv, bf_ref_v4_recheck.csv', 'exp2_n.m, bf_ref_v4.m, bf_recheck_n18.m, summarize_v4.py'),
    'gpu_phase': ('results_v3/v3_gpu.csv, run_details.csv, run_memory.csv', 'exp2_n.m, run_v3.py, summarize_v3.py'),
    'real_v3': ('results_v3/v4_time.csv, bf_ref_v4.csv', 'exp7_real.m, bf_ref_v4.m, summarize_v4.py'),
    'window': ('results_v3/exp13_window.csv, exp13_window_check_bf.csv, steps_done.csv',
               'exp13_window.m, exp13_window_bfcheck.m, run_v3.py'),
}

FIG = {
    'eogpair': ('results_v3/logs/ex_canonical.mat', 'ex_canonical.m'),
    'dprofile': ('results_v3/logs/ex_canonical.mat', 'ex_canonical.m'),
    'paa': ('results_v3/logs/ex_canonical.mat', 'ex_canonical.m'),
    'masserr': ('results_v3/exp0_mass_grid.csv', 'exp0_mass_versions.m'),
    'mompver': ('results_v3/summary_exp8_momp_versions.csv', 'exp8_momp_versions.m'),
    'ktipcmp': ('results_v3/ex_canonical.csv', 'ex_canonical.m'),
    'lbex': ('results_v3/logs/ex_canonical.mat', 'ex_canonical.m'),
    'lbmp': ('results_v3/logs/lbmp_profiles.mat, test_lbmp.csv', 'test_lbmp.m'),
    'illus_series': ('results_v3/logs/illus/EOG50_m512.mat', 'illus_momp_trace.m'),
    'illus_rounds': ('results_v3/logs/illus/EOG50_m512.mat', 'illus_momp_trace.m'),
    'ui_main': ('results_v3/ui_capture.csv', 'capture_ui.m'),
    'ui_table': ('results_v3/ui_capture.csv', 'capture_ui.m'),
    'ui_detail': ('results_v3/ui_capture.csv', 'capture_ui.m'),
    'ui_stream': ('results_v3/ui_capture.csv', 'capture_ui.m'),
    'thumbs': ('results_v3/bf_reference.csv', 'bf_reference.m'),
    'time_n': ('results_v3/summary_exp2_n.csv', 'exp2_n.m'),
    'prune_n': ('results_v3/summary_exp2_n.csv', 'exp2_n.m'),
    'eogscale': ('results_v3/summary_exp2e_n.csv, summary_exp3e_m.csv', 'exp_eog50.m'),
    'time_m': ('results_v3/summary_exp3_m.csv, exp3_dsr_ablation.csv', 'exp3_m.m'),
    'noise': ('results_v3/summary_exp4_noise.csv', 'exp4_noise.m'),
    'dist': ('results_v3/logs/exp4/distributions.mat', 'exp4_noise.m'),
    'cost': ('results_v3/exp5_cost_model.csv', 'summarize_results.m'),
    'anytime': ('results_v3/logs/exp2/*.mat', 'exp2_n.m'),
    'real': ('results_v3/summary_exp7_real.csv, exp7_datasets.csv', 'exp7_real.m'),
    'real_motifs': ('results_v3/summary_exp7_real.csv', 'exp7_real.m'),
    'tn8': ('results_v3/exp10_engine.csv, exp10_recompute.csv, exp10_ui.csv', 'exp10_streaming.m'),
    'window_trace': ('results_v3/exp13_window_trace.csv', 'exp13_window.m'),
    'time_n_gpu': ('results_v3/v4_time.csv, bf_ref_v4.csv, bf_ref_v4_recheck.csv', 'exp2_n.m, bf_ref_v4.m, bf_recheck_n18.m, make_figures_v3.m'),
    'real_v3': ('results_v3/v4_time.csv, bf_ref_v4.csv', 'exp7_real.m, bf_ref_v4.m, summarize_v4.py'),
}


def source(kind, key, default='Nhóm thực hiện'):
    """Chuỗi nguồn cho chú thích: 'Nhóm thực hiện; số liệu: <file> (<script>)'."""
    d = (TAB if kind == 'TAB' else FIG).get(key)
    if not d:
        return default
    return f'{default}; số liệu: {d[0]}, tạo bởi {d[1]}'
