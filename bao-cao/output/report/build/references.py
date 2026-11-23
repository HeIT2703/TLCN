# -*- coding: utf-8 -*-
"""Tài liệu tham khảo bổ sung [19] trở đi, cùng định dạng với các mục [1]-[18]:
số thứ tự in đậm, tên bài trong ngoặc kép, nơi công bố in nghiêng."""
import docx_lib as D

PPR = '<w:spacing w:before="80" w:after="80" w:line="360" w:lineRule="auto"/>'

REFS = [
    (19, 'Z. Zimmerman, K. Kamgar, N. S. Senobari, B. Crites, G. Funning, P. Brisk, and E. Keogh, “Matrix Profile XIV: '
         'Scaling Time Series Motif Discovery with GPUs to Break a Quintillion Pairwise Comparisons a Day and Beyond,” ',
     'Proceedings of the ACM Symposium on Cloud Computing (SoCC)', ', 2019.'),
    (20, 'C.-C. M. Yeh, N. Kavantzas, and E. Keogh, “Matrix Profile VI: Meaningful Multidimensional Motif Discovery,” ',
     'IEEE International Conference on Data Mining (ICDM)', ', 2017.'),
    (21, 'G. B. Moody and R. G. Mark, “The Impact of the MIT-BIH Arrhythmia Database,” ',
     'IEEE Engineering in Medicine and Biology Magazine', ', vol. 20, no. 3, pp. 45–50, 2001. Dữ liệu: PhysioNet, '
     'doi:10.13026/C2F305.'),
    (22, 'A. L. Goldberger, L. A. N. Amaral, L. Glass, J. M. Hausdorff, P. Ch. Ivanov, R. G. Mark, J. E. Mietus, G. B. Moody, '
         'C.-K. Peng, and H. E. Stanley, “PhysioBank, PhysioToolkit, and PhysioNet: Components of a New Research Resource '
         'for Complex Physiologic Signals,” ', 'Circulation', ', vol. 101, no. 23, pp. e215–e220, 2000.'),
    (23, 'A. Trindade, “ElectricityLoadDiagrams20112014,” ', 'UCI Machine Learning Repository',
     ', 2015, doi:10.24432/C58C86.'),
    (24, 'G. B. Moody, “MIT-BIH Long-Term ECG Database,” ', 'PhysioNet', ', 1999, doi:10.13026/C2KS3F.'),
    (25, 'M. Shahcheraghi et al., “MOMP: Motif-Only Matrix Profile – supporting page, source code and datasets,” ',
     'https://sites.google.com/view/momp2024', '; mã nguồn: https://github.com/maryam-shchgh/momp (truy cập 11/2026).'),
    (26, 'E. Keogh et al., “The UCR Matrix Profile Page,” ', 'https://www.cs.ucr.edu/~eamonn/MatrixProfile.html',
     ' (truy cập 11/2026).'),
    (27, 'E. Keogh, “100 Time Series Data Mining Questions (with answers!),” ', 'University of California, Riverside',
     ', dữ liệu kèm theo: https://www.cs.ucr.edu/~eamonn/HundredQuestions.zip (truy cập 11/2026).'),
    (28, 'A. Mueen and E. Keogh, “Online Discovery and Maintenance of Time Series Motifs,” ',
     'Proceedings of the 16th ACM SIGKDD International Conference on Knowledge Discovery and Data Mining (KDD)',
     ', pp. 1089–1098, 2010, doi:10.1145/1835804.1835941.'),
]


def build():
    out = []
    for num, head, venue, tail in REFS:
        xml = (D.run(f'[{num}]', bold=True) + D.run(' ' + head) + D.run(venue, italic=True) + D.run(tail))
        out.append(D.p(xml, PPR))
    return out
