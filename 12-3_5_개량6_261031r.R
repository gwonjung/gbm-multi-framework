# ══════════════════════════════════════════════════════════════════
# [REV-261031r] ALIGN-LINCHAMP — 261026q 위에, 라벨 주입 보정 · 코호트 쏠림 · 트리 챔피언을 고침 (GBM 3개 · 벤치마크는 L1·L2·B1만) · 이 파일 N-R
#   근거: claude/AUDIT-OVERFIT-BATCH-CONTAM_261030.md · claude/RUN-15-Balance-Eval_261031.md (15 독립 평가 · 코호트 안 순열 대조)
#         Group 보존 ComBat 은 무작위 라벨도 갈랐다 (코호트 안 순열 AUC N-P 0.97 · N-R 1.00) · 원발 기준 정렬은 0.48–0.51
#   변경 기록: claude/FIX-ALIGN-LINCHAMP_261031r_Find_Before_After.md
#   A1 Part 1   : [ALIGN-P] 코호트마다 기준 원발(anchor)을 떼어 그 평균 · SD 로 코호트를 정렬 (구: ComBat mod = ~Group)
#                 이 트랙 ALIGN_MODE = 공통 규칙으로 판정 (원발만 버려 코호트 안 1:1 이 되면 match, 아니면 half) → 이 트랙 예상 half — 원발 환자 절반이 기준
#                 기준 원발은 정렬에만 쓰고 TRAIN 에서 뺀다 · 원발이 없는 코호트(cgga_norm)는 정렬할 수 없어 뺀다
#   A2 Part 1   : ComBat mod = NULL 판은 4.11 민감도(B)로만 · Group × Batch rank 검사는 중단 대신 기록
#   L1 PART 2   : [LIN-CHAMP] 앙상블 4종 구성 · 챔피언을 선형 기본 모델에서 (리더보드는 전 계열 그대로)
#   L2 PART 2   : [LB-OOF] 리더보드 AUC_OOF · AUC_OOF_Within · AUC_Basis 열 — 앙상블 AUC 가 재대입임을 표시하고 OOF 로 다시 잰다 (선정 규칙은 그대로)
#   C1 PART 2   : [CV-STRAT] 환자 단위 fold 를 코호트 × 군 구성으로 층화 — P-R 의 코호트 안 1:1 이 학습 fold 에서도 유지 (모의 귀무 AUC 0.42 → 0.49)
#   V1 4.5 LOCO : 코호트 = Cohort_ID (구: Batch 정규식 → CPTAC-3 · GSE301596 이 빠지고 CGGA 3개가 하나로) · 행렬 = 정렬 TRAIN
#   V2 4.11     : A = 정렬 TRAIN (라벨 미주입) · B = ComBat mod = NULL · 표기 갱신
#   V3 4.11     : 코호트 안 AUC (AUC_Within_Cohort) — 정렬 뒤에도 N-P · N-R 의 통합 AUC 에는 코호트 구성 몫이 남는다 (성능 근거 = 코호트 안 AUC · LOCO)
#   B1 잔버그   : 4.7 제목 [Unknown_Track] · 벤치마크 그림(값 1개짜리 상자 → 평가 엔진별 색 점) · 4.6 Real AUC 글자 잘림 · 4.5 Inflation 글자 겹침
#   R1 결과 폴더: D:/Combined_Analysis_Results_v26_Normal-Recurrence DEG-ML(NR개량r)  — 261026q 결과를 덮어쓰지 않는다
#   영향: TRAIN 표본 구성 · DEG · 1차 ML · 최종 마커 · Gatekeeper · 2차 · 생존 · 검증 수치가 모두 다시 나온다 (비교 기준 = 261026q 결과 폴더)
# ══════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════
# [REV-261026q] 2ND-TIER — 261019o 위에, 2차 단계를 '재정렬'에서 '티어 리스트(S · R · C) + 궤적 주석 + 궤적–예후 연관'으로 바꿈 (GBM 3개 + 벤치마크 3개 공통)
#   근거: claude/RESULT-BPWV-v2-eval_261026.md — 사전 지정 환자 수준 nested CV 에서 2차 재정렬(하이브리드 · v2 수축)이 생존 단독보다 낫지 않았다
#   명세: claude/SPEC-2ndTier-TierList_261026.md (잠금 2026-10-26 20:19 KST) · 변경 기록: claude/FIX-2NDTIER_261026q_Find_Before_After.md
#   T1 PART 2.5 : 구 BPWV-R(참조 풀 부트스트랩 LASSO · 하이브리드 0.5/0.5) → S(Cox BH<0.05) · R(상보쌍 반표본 100쌍 · 빈도 ≥0.6 · 방향 ≥0.9) · C(나머지 · RF 순)
#                 + 19 수식은 주석 · 연관 분석 특성으로만 · 트랙 예후 신호 판정(반분 θ̂ r) · S9t_2ndTier_TierList.xlsx
#   T2 하류     : 마스터 랭킹 파일 · 열 호환 (Master_Rank = S → R → C · Final_Master_Score = 순위 단조값) · 잠금 가중 = 상위 20 동일 가중
#                 (분류 sign(logFC) · 예후 C-index sign(β)) · LOCO · Deliverables 03 · 보고서 10B/10C · 해석 가이드 문구
#   T3 평가     : 4.6-HYB 삭제 · 4.8(A5) → 선정 규칙 nested CV (최종 · 생존 · RF · 무작위 20) · 4.9 → 1차 OOF 참조 + 2차 상위 20
#   T4 표기     : 잠금 검증 · PPT · Bridge 그림 제목/범례와 Script 8 로그의 'BPWV' 를 '2nd tier' 로 (계산 그대로 · 열 이름은 하류 호환을 위해 유지)
#   영향: 1차 ML · Gatekeeper · Module 2 Cox(Clean_Biomarkers RF 순) · 외부 검증 절차는 그대로. 2차 상위 20 목록과 2차 점수 값은 바뀐다.
# ══════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════
# [REV-261019o] FIX-BT — 261018n 위에, Script 8 의 실행 오류 1건과 그림 2건만 고침 (GBM 3개 + 벤치마크 3개)
#   BT1 Module 2 apply_risk_strat(): coxph 계수 이름의 백틱(`STXBP5-AS1`)을 떼고 발현 행과 맞춤
#       (구: GBM 12 N-R 실행이 "객체 'STXBP5-AS1'를 찾을 수 없습니다" 로 중단) · 모형 유전자가 발현 행렬에 없으면 이름을 밝히고 중단
#   BR1 Module 9 Bridge 그림: 1차 · 2차 점수를 표본 ID 로 맞춤 · 맞출 수 없으면 그림 생략 (구: 순서가 달라 군 색이 엇갈림 · 길이가 다르면 runif 난수)
#   TT1 Module 4.8 그림 제목의 트랙 표기 (N-R · P-R 파일만 — 구: 'N -> P Transition')
#   영향: 1·2차 ML · Gatekeeper · BPWV · 검증 · 생존 수치는 그대로. 상위 10 유전자에 하이픈 이름이 없던 실행은 Module 2 결과도 같다.
# ══════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════
# [REV-261018n] FIX-ARR-RELABEL — 261017m 위에, REMBRANDT 가공 행렬의 행 이름을 HG-U133 Plus 2.0 블록 순서로 되돌림 (GBM 3개 · 벤치마크는 261017h 그대로)
#   근거: diag_rembrandt_rows_261017m (표본 ↔ 중앙값 r 0.93 · 성별 신호가 강한 행 36 개가 다른 이름 아래) · diag_rembrandt_blocks_261018 (아래 N1 주석의 수치)
#   N1  ARRAY_CFG alt 에 relabel 규칙 · 파일 구성(종류별 개수) 명시
#   N2  .relabel_u133p2(): [AFFX 62][U133A C 정렬][U133B C 정렬][Plus 신규] 로 이름을 되돌리고 AFFX · Plus 신규 행은 버림 · 구성이 다르면 되돌리지 않음
#   N3  .alt_expr() 가 읽은 직후 규칙을 적용 (규칙 없는 코호트는 그대로)  ·  N4  되돌림 요약을 속성으로
#   영향: ARR 의 REMBRANDT 값만 (U133A·B 44,692 프로브 세트 · Plus 신규 9,921 제외). 정합 점검(J6 · L4)은 되돌린 값으로 그대로 돈다.
# ══════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════
# [REV-261017m] FIX-ARR-MAP — 261017l 위에, REMBRANDT 실제 파일 구조에 맞춰 열 → GSM 대응만 고침 (GBM 3개 · 벤치마크는 261017h 그대로)
#   근거: inspect_rembrandt_261017l 출력 — GeneExpression 열 542 = CEL 이름(00518392_U133P2) · 행 = GPL570 프로브 · 머리줄에 첫 열 이름 없음(V1)
#         biospecimen_mapping = SUBJECT_ID · BIOSPECIMEN_ID(앞에 R 이 붙인 X) 두 열 — GSM 열 없음 → l 로는 매칭 0 → series_matrix 로 돌아가 정합 점검에서 빠졌을 것
#   M1  열 → GSM: series_matrix 원본 CEL 이름(supplementary_file) · title 등과 직접 / 대응표 BIOSPECIMEN_ID → SUBJECT_ID ↔ series_matrix title 등 / title 앞부분
#       — 가장 많이 맞는 길 · X 접두어 제거 · 겹치는 키와 같은 GSM 으로 맞은 두 열은 버림
#   M2  로그에 대응 검증 수치 (series_matrix 전부-NA 어레이와 겹친 열 · 값이 있는데 대체 행렬에 없는 어레이)
#   영향: ARR(탐색적 외부검증 2)의 대체 행렬 열 대응만. 나머지는 261017l 과 같다.
# ══════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════
# [REV-261017l] FIX-ARR-ALT — 261017j 위에, REMBRANDT series_matrix 정합 실패 대응 (GBM 3개 · 벤치마크는 261017h 그대로 · 261017k 의 CEL 경로는 쓰지 않음)
#   근거: diag_labels_261017j — GSE108474 series_matrix XIST ↔ Y 유전자 r = 0.07 (542 표본) · 학습셋과 최대 상관 0.1 (다른 어레이 0.7)
#   L1·L2·L3 REMBRANDT 값은 제출자 보충 파일 GSE108474_REMBRANDT_GeneExpression.txt 에서 (행 · 열 형식 자동 판별 · biospecimen 대응표 · 제출자 QC 탈락 8 제외)
#   L4       발현값 정합 점검(XIST ↔ Y)에 실패한 코호트는 검정을 모두 건너뜀 — 잡음에서 나온 숫자가 결과표에 들어가지 않게
#   L5       REMBRANDT 임상표를 환자(PARENT_ID) 단위로 — 같은 환자 어레이는 1개만 생존 · 표본 행에 없으면 환자 행 생존
#   영향: ARR(탐색적 외부검증 2)만. 1·2차 ML · Gatekeeper · 내부 검증 · RNA-seq 외부검증 · 생존 분석은 261017j 와 같다.
# ══════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════
# [REV-261017j] FIX-ARR-CLIN — 261017i 위에, 어레이 외부검증 2 의 생존 · 정상 판정만 고침 (GBM 3개 · 벤치마크는 261017h 그대로)
#   J1·J3·J4 REMBRANDT(GSE108474) 생존을 GEO GSE108476 보충 임상표에서 붙인다 (SUBJECT_ID ↔ title · 월 → 일 · 환자당 1 어레이) — 파일이 없으면 이유를 남기고 건너뜀
#   J5       ARR 생존 검정(C · D)의 대상군을 트랙의 Cox 군으로 (N-P Primary · N-R/P-R Recurrence — H5 와 같은 원칙)
#   J1·J2    상업용 구매 RNA 정상 배제 스위치 ARRAY_CFG$exclude_commercial (GSE16011 Qiagen 1 · 기본 TRUE = ARR-3 원칙)
#   J6       코호트마다 발현값 정합 점검 XIST ↔ Y 유전자 상관 (REMBRANDT 는 학습셋과 최대 상관 0.1 — 생존 검정 전에 확인)
#   영향: ARR(탐색적 외부검증 2)만. 1·2차 ML · Gatekeeper · 내부 검증 · RNA-seq 외부검증 · 생존 분석은 261017i 와 같다.
# ══════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════
# [REV-261017i] FIX-ARR-LAB — 261017h 위에, 외부 코호트 진단(External_label_diag_261017)에서 드러난 것만 고침 (GBM 3개 · 벤치마크는 261017h 그대로)
#   I5·I6·I7 ARR 라벨: 'pGBM' 을 Primary 로 (구: GSE111260 원발 GBM 36 → Other_glioma) · 'grade: 2' · AIII 등 · 진단값 normal · mixed · IDH-mutant 배제 · 남은 표본의 진단값 로그
#   I3       ARR 로더: 발현값이 전부 NA 인 표본 제거 (GSE108474 8 표본 — 구: z 에서 0 이 되어 평균 표본처럼 섞임)
#   I2·I4    ARR 로더: 플랫폼별 파일이 여럿이면 큰 파일부터 · 심볼 유전자 5000 미만(miRNA 등)이면 멈춤
#   I1·I8    주석을 실제 파일 내용으로 (GSE25632 정상 5 는 miRNA 파일에만 · REMBRANDT 생존은 별도 표 · GSE121720 MES 19 · RTK_II 17)
#   I9·I10   GEO 로더: 메타 · 발현 대응 로그 · GSE263588 은 특성 cell line 이 Recurrent 면 Recurrence (재발 세포주가 Primary 에 섞이는 것 차단) · 판정표 로그
#   영향: ARR(탐색적 외부검증 2) 라벨 · 표본 수 · 로그. GSE263588 은 재발 세포주가 Primary 로 들어가 있던 경우에만 N-P 외부검증 표본 수가 준다. 1·2차 ML · Gatekeeper · 내부 검증 · 생존 분석은 261017h 와 같다.
# ══════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════
# [REV-261017h] FIX-121720 — 261017g 위에 GSE121720 · Module 2 만 고침 (GBM 3개 파일 · 벤치마크는 261017g 그대로)
#   H1·H3 GSE121720 무진행생존(PFS)을 읽어 RFS 칸에 (구: NA 고정 → Module 2 외부 RFS 매번 건너뜀) · key 로 읽는 특성 헬퍼
#   H2    GSE121720 IDH-mutant 판정을 key 로 (구: 'IDH-mut 0' — GEO 설계상 IDH 아형 12개가 N-P 외부검증 Primary 60 에 들어갔다)
#   H4    (13 만) CSPMI 목록에서 GSE121720 삭제 — 본 로더 저장본을 IDH 배제 없는 63샘플판으로 덮어쓰던 것 차단
#   H5    Script 8 Module 2 생존 그림을 Cox 적합 군만 · 환자당 1샘플로 (구: 다른 군 · 평가하지 않는 코호트까지 섞임)
#   영향: N-P 외부검증 GSE121720 (Primary 60 → 48 예상) · 외부 C-index · Module 2 그림. 1·2차 ML · Gatekeeper · 내부 검증은 그대로.
# ══════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════
# [REV-261017g] LOG-AUDIT — 261017f 위에, 실행 로그에서 '건너뛰어진 · 실패한' 단계만 고침 (1·2차 ML · Gatekeeper · 검증 AUC 계산은 안 건드림)
#   G1 (벤치마크만) MR 호출 보호 — MR_OUTCOME_ID · OPENGWAS_JWT 가 없으면 부르지 않음 (구: 401 오류 29회)
#   G2 Module 4.A.6 — 분산 0 CIBERSORT 세포형 제외 (구: Bench LUAD 에서 corrplot hclust 오류로 모듈 전체 실패)
#   G3 ARR 로더 — 선형 강도의 음수를 0 으로 막고 log2 (구: NaN 생성)
#   G4 ARR — 건너뛴 검정(A2 · C · D)을 이유와 함께 로그 · 표에 남기고 표본 라벨 판정표 저장 (구: 조용히 건너뜀)
#   G5 단일 유전자 GSEA — nPermSimple = 10000 (설치 판본이 못 받으면 구 동작) · 불균형 통계로 P 값이 NA 되던 경로 감소
#   G6 PART 4 그림 라벨 이모지 제거 (PDF 글자 깨짐)
#   G7 ARR 생존 열 고르기 — IDH 등 분자 '상태' 열 · PFS 열을 생존으로 오인하지 않게 (GSE16011 투입 전 예방)
# ══════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════
# [REV-261017f] FIX-GK-NAMEMAP — 하이픈 유전자 이름 대응 (261012d 위에 이것만 고침)
#   원인: 1차 ML(caret)은 make.names 이름(HLA-DQA1 → HLA.DQA1)으로 학습하는데, Gatekeeper 가 그 이름을 발현 행렬의
#         원래 심볼과 그대로 비교해 하이픈 유전자를 'Cox 불가'로 제외했다 (개량6 실행: GBM N-P 6 · N-R 13 · P-R 1 ·
#         벤치마크 N-P LUAD 3 · LUSC 2 · BRCA 5). 같은 경계에서 이름이 섞이던 곳이 4군데 더 있었다.
#   처리: ml_dat_raw 를 만들 때 대응표 ML_SAFE2ORIG 저장 → RF 는 안전 이름으로, Cox 부터는 원래 심볼로 (A1~A4)
#         · 챔피언 feature_lists 는 안전 이름 유지 (A5) · GEO 투사용 전체 풀 Cox (A6) · PART 4 마커 벤치마크 (A7) · Ablation (A8)
#   영향: Gatekeeper 입력 수(BH m) · 후보 집합 · BPWV 학습 집합 · 마스터 랭킹 이후 전부 → 다시 실행해야 한다.
#         1차 ML 토너먼트(리더보드)는 바뀌지 않는다 — 재실행 후 리더보드가 이전과 같으면 재현성 확인도 된다.
#   + SCRIPT8-GATE-SYNC (11-개량6e 와 같은 수정): Script 8 이 Gatekeeper 를 다시 판정하지 않고 Script 5 결과를 그대로 쓴다.
#         이름 수정으로 Script 5 목록이 바뀌므로, RELAXED 일 때 Script 8 재판정이 갈라질 수 있는 여지를 함께 막는다.
# ══════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════
# [REV-261012d] XGB-COMPAT — XGBoost 를 빼지 않고 호환 패치로 살림 (261012c 위에 이것만 더함)
#   원인: xgboost 3.x 의 부스터는 원소를 덧붙일 수 없는 ALTREP 리스트 → caret 'xgbTree' 가 매 fold 에서
#         'ALTLIST classes must provide a Set_elt method' 로 실패 (topepo/caret#1412 · 개량5 로그 'NAs :108' 11회)
#   처리: caret 사용자 정의 모델 XGB_COMPAT — 부스터를 list(booster = …) 로 감쌈 · 튜닝 변수와 기본 격자(108)는
#         caret xgbTree 정의를 그대로 씀 · nthread = 1 (caret 병렬과 겹치지 않게)
#   안전: Script 5 에서 작은 모의 자료로 자가 시험 → 실패하면 XGBoost 만 빼고 로그에 남김 (실행은 멈추지 않음)
#   결과: 분류기 21개 · 조합 223개 (개량5 설계와 같음) — 이번에는 XGBoost 11개 조합이 실제로 적합된다
# ══════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════
# [REV-261012c] NeuralNet 입력 상한 500 → 1000 — 개량5 실행 로그 대조 결과 반영
#   개량5 에서 nnet 은 기본 MaxNWts(1000) 때문에 입력 ≈997개까지는 은닉 1칸만이라도 맞았다. 상한 500 이면
#   그 사이(500~997) 조합이 새로 빠질 수 있어 1000 으로 올림 → 개량5 에서 맞던 NeuralNet 조합은 전부 그대로 맞고,
#   이제 은닉 1·3·5 칸 전부를 맞춘다. 1,000 초과(특징 선택 없는 조합: N-P 3,126 · N-R 2,714 입력)만 건너뛰고 기록.
# ══════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════
# [REV-261012b] 개량6b — GBM 12 (N-R) · 261012 판 위에 두 가지만 더함
#   GK-NOCAP   : Gatekeeper 입력 상한(20) 제거 — 챔피언 유전자 전부(개량5 기준 N-P 98 · N-R 207 · P-R 52)가
#                Cox · BH · Paradox 를 거친다. RF 중요도는 순서(최종 목록 · 비교용 상위 20 집합)에만 쓴다.
#                BH 의 m 은 그대로 '실제로 검정한 유전자 수'. 하류(잠금 검증 · 그림)는 마스터 순위 상위 20 을 쓴다.
#   REF-EXPAND : BPWV-REF 참조 풀이 300개 미만이면 DEG 결과 P 값 순으로 채움 — 후보가 늘어도 가중치 학습 유전자가
#                모자라지 않게 (P-R: DEG 58개 → 후보를 빼면 학습 6개가 될 수 있었음). 300개 이상인 트랙은 변화 없음.
# ══════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════
# [REV-261012] 개량6 — GBM 12 (N-R) · GBM 11/12/13 공통 패치 (10/12 진단 2건 반영)
#   ① FIX-GK-ORDER : Gatekeeper 입력 20개를 RF 중요도 계산 '뒤'에 고름 (개량5: 챔피언 목록 앞 20개만 RF → logFC 순 편향)
#                    발현 행렬과 이름이 다른 유전자(make.names)는 미리 빼고 로그에 기록
#   ② XGB-COMPAT   : (261012d) XGBoost 를 xgboost 3.x 호환 래퍼로 복구 — 부스터를 일반 리스트로 감싸 caret 이 필드를 붙이게 함 (11개 조합 다시 적합)
#   ③ NNET-FIX     : NeuralNet 가중치 한도(MaxNWts)를 입력 수에 맞춤 · 입력 1,000개 초과 조합은 명시적으로 건너뜀
#   ④ FIT-LOG      : 적합 실패 모델을 로그와 ML_Tournament_Fit_Failures.xlsx 에 남김 (조용히 빠지지 않게)
#   ⑤ PY-OFF       : 호출되지 않던 Python 엔진(reticulate · POT · PyTorch) 제거 — 결과 영향 없음 · conda 환경 불필요
#   ⑥ OS-REC       : 재발 표본 생존 시계 통일 — 시간 0 = 분석한 표본을 얻은 시점
#                    TCGA·CPTAC 재발 표본 OS = OS − 첫 재발(진행)일 (GDC) · CGGA 는 이미 재발 수술 기준 (10/12 진단 확인)
#                    재발일이 없거나 OS 이후인 표본은 생존 단계에서만 제외 · 원래 값은 OS_Time_dx 에 보존
#   ⑦ OS-REC-SENS  : Gatekeeper 후보 HR 을 CGGA 만 · 코호트 층화 · 개량5 식으로도 계산 → 00_OS_REC_Sensitivity_Gatekeeper.xlsx
#   ⑧ S10-COUNT    : Script 10 탈락 집계를 실제 통과(마스터 랭킹) 기준으로 — RELAXED·DISABLED 의 통과·탈락 이중 집계 정정
#   ⑨ SGBM         : CGGA 이차성(조직학 sGBM 또는 PRS_type Secondary) 배제를 명시 · 배제 수를 원 임상표에서 셈
#                    (개량5 로그의 'sGBM 배제 0' 은 이미 빠진 뒤에 센 값 · 게이트 통과 표본은 그대로)
#   검증  : 구문 검사 · 바뀐 블록 단위 시험(모의 자료) · 앵커 개수 확인
# ══════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════
# [REV-261005] 공통 정정 — GBM 11/12/13 · Benchmark 11/12/13 동일 적용
#   UNMEASURED : 학습 코호트 안에서 분산 0 인 유전자를 유전자 교집합 직후 제외 (GDC STAR 계수가 다른 유전자와 겹치거나
#                사본이 많은 유전자를 그 코호트 전 표본 0 으로 남김 → 측정 방식 차이가 발현 차이로 잡히던 문제) · S15b 기록
#   LOCO-CONST : LOCO 의 RF 입력이 학습 표본에서 전부 상수면 RF 를 건너뛰고 AUC NA (randomForest 의 뿌리 노드 무한 재시도 방지)
#   LOCO-NAMES : LOCO 1차 고정 마커 열 이름을 make.names 로 통일 (특수문자 유전자명 대비 · 세 트랙 일치)
#   LOCO-DUP   : 13 계열 LOCO 의 nested_train 중복 조각 제거 (GBM 13 은 260929e 에서 이미 반영)
# ══════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════
# [REV-UNI-260922] 6개 스크립트 공통 보정 (11/12/13 × GBM/Benchmark 동일 적용)
#   FIX-B4  : Script 8 위험모형 적합 = 생존 대상군(Recurrence) · 환자당 1샘플 · 유효 생존만
#             Script 9 다변량 Cox 도 같은 기준 · "독립 예후인자" 판정은 Risk_Score P<0.05 일 때만
#   FIX-B5  : WGCNA soft power 를 부호 있는 R²(-sign(slope)·R²) ≥ 0.85 첫 power 로 (기울기 양수 배제)
#   FIX-C3  : 면역 추정 입력 2^x-1 의 음수(ComBat 산물)를 0 으로 절단
#   GATE    : 트랙 성립 조기 판정을 세 트랙 모두에 (N 포함 트랙: Normal ≥ 20 · R 포함 트랙: Recurrence ≥ 8)
# ══════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════
# [REV-260922] 12-3.5 N-R (Normal vs Recurrence) — 11-3.5 개량3 기반 통개량
#   ★N-R 트랙 (12-3.5)★ 11-3.5 개량3(N-P)을 기반으로 대비만 Normal vs Recurrence 로 전환
#     · DEG · ML · WGCNA · locked 검증 · 생존(Cox 게이트 포함)의 사례군 = Recurrence (구 12-3.5 · 13-3.5 관례)
#     · 3-way 궤적(BPWV 수식 · Non-monotonic · NvP/NvR/PvR 다중 대비)과 로더는 그대로
#     · 외부검증: N·R 을 모두 가진 외부 조직 코호트가 없다 (CPTAC-3 는 TRAIN) → 축 D3 평가 대상 0,
#       모든 외부 코호트는 DB_only. 성능 근거는 환자 단위 CV 와 3-way 내부 일관성으로 한정한다
# [REV-260921] 수정 이력 (11-3.5 N-P 계승)
#   FIX-A1   : 검증 코호트를 COHORT_PLAN(holdout/external1/observe)에서 결정
#   FIX-A2   : TRAIN 코호트 검증 편입 차단(stop) + 이번 실행 이전 파일(잔존) 검증 제외
#   FIX-A3   : 외부 코호트는 AUC 가 주지표. 임계값 지표는 전이 불가로 표기, 붕괴 경고
#              TRAIN 행은 재대입(resubstitution) 값 — 보고 금지 표기
#   FIX-IDH  : CPTAC3 IDH 미상 잔존 (TCGA·CGGA 와 동일 기준: 확정 mutant 만 배제)
#   FIX-CONS : 'Multi-Cohort Consensus' 가 TRAIN 랭킹 6회 복제였음 → TRAIN 단일 랭킹으로 정정
#   MR-OFF   : 목업(rnorm) MR 모듈 삭제 · 하드코딩 토큰 삭제 · RUN_MR 스위치
#   FIX-MT   : linkET 함수명 qcorplot → qcorrplot
#   FIX-UNIT : RNA-seq 전 코호트 log2(TPM+1) 통일 (마이크로어레이 제외)
#              · 단위 선언형 to_log2tpm_declared() — TPM/FPKM 선언 + 불일치 경고 + SCALE_AUDIT 기록
#              · CGGA_Normal_20: FPKM→TPM 변환 누락 수정
#              · CGGA 3종: 공통 유전자 기준으로 FPKM→TPM (파일마다 유전자 수가 달라 TPM 분모가 달랐음)
#              · GEO301596: 조건부(max>50) log → 선언형 변환
#   S-NS v1  : (구 TRAIN 기준 결과 — PLAN-UNI 로 TRAIN 이 바뀌어 재실행 필요)
#   PLAN-UNI : 코호트 계획을 통합형(26_06_29) 층 구조로 전환
#   EVAL-AXIS: 트랙별 검증 축 — N-P 는 D1, P-R 은 D2 코호트만 평가. 나머지는 DB_only 로 기록
#   EXT-NORM : 외부 정규화 체계 — 스케일러 동결(S5-a) · indep/frozen/hybrid 3종(S5-b) · BPWV 외부적용(W1)
#              다구역·반복 채취 코호트는 TumorID / 환자×군 단위 AUC 병기
#   ARR      : 외부검증 2 어레이 순위 전용 모듈 — 통합형 ARR 이식 (트랙 대비 인식)
#   DB       : DB1 원자료 · DB2 통합(교집합/합집합) · DB5 층별 보정 · DB3 결과 — DB_Package/
#   DB-META  : 메타 정규화(harmonize_meta — Age 일/년 혼재 교정) · 원천 메타 전 열 보관(DB0)
#              모든 표 CSV(BOM)+XLSX(README 시트) · 발현은 CSV.gz · 감사표·컬럼 사전
#   EXP-DB   : GBM 데이터베이스 확대 기조 — 홀드아웃 폐지(cgga325 → TRAIN)
#              + GSE139533 · GSE155434 로더 이식 (P-R 외부검증 D2, 통합형 P9-2/P9-3)
#              원칙: 학습은 최대화하되 트랙별 조직 외부검증 코호트는 반드시 남긴다
#              TRAIN = tcga · cgga325 · cgga693 · cgga_norm · cptac3 · GSE301596 학습블록 (EXP-DB)
#              외부검증1 = GEO RNA-seq · 외부검증2 = 어레이(순위 전용)
#              GSE301596 은 환자 블록 분할(통합형 R2) + 라벨 게이트(통합형 R0-auto)
#   [REV-260928] 실행 로그 에러 수정
#   FIX-CB     : 4.A immunedeconv cibersort — Moonerss cibersort() 어댑터를 CIBERSORT.R 로 등록해 실행 (구: 미등록으로 매번 실패)
#   FIX-NOMO   : Module 5(v36.2) datadist 가 전부 NA 인 RFS_Time 에서 중단 → 모델 열만 · cmethod KM · time.inc = 1
#   FIX-ARR-SYM: 어레이 심볼 열 탐지 확장 (Symbol · gene_assignment · Brainarray Entrez_at) — GSE111260 · GSE25632
#   FIX-MANTEL : mantel_test spec/env 뒤바뀜 교정 (N-R 'In index: 1.' 에러 · N-P/P-R 연결선 미표시)
#   NESTED-CV  : [PART 4.11] 1차 ML 챔피언을 환자 단위 fold 안에서 DEG→특징선택→분류기 전부 재수행해 내부 AUC 재추정
#                (토너먼트 · 최종 마커는 변경 없음. 결과: 4_ML_Model_Evaluation/4.11_Nested_CV_and_ComBat_Sensitivity.xlsx)
#   SENS-COMBAT: Group 공변량 없는 ComBat 판(Combined_Expr_TRAIN_ComBatNoMod.rds)으로 4.11 재평가 + 최종 마커 유지 비교
#                (민감도 분석 전용 — 주 분석 DEG · ML · BPWV 에는 쓰지 않음)
#   SEED       : 시드 없던 난수 단계 고정 set.seed(123) — 어레이 퍼뮤테이션 P · 4.A.1 CIBERSORT 퍼뮤테이션 ·
#                노모그램 부트스트랩 보정 2곳 (추가 블록·버그 수정으로 난수 소비가 바뀌어도 값 불변)
#   [REV-BPWV-260929] BPWV 메타 가중 학습 교정
#   BPWV-REF   : 수식 가중치를 최종 후보(5~16개)가 아닌 트랙 DEG 풀 전체에서 학습 → 최종 후보에 적용
#                (구: 관측 = 후보 유전자 수라 N-P·P-R 안정 수식 0개 → 가중치 0 → 랭킹 = Cox P 순위)
#                F16(HR 사용) 설명변수 제외(목표와 순환) · 폴백 사슬 · 03b 학습 점수 풀 전체 저장 · S9b 감사 파일
#   A5-ORDER   : A5 Jaccard 후보 유전자 이름을 X_meta 행 순서로 (구: 랭킹 순서로 붙여 이름이 어긋남)
#   FIX-4.9    : 4.9 의 2차 = BPWV 가중 점수(잠금 검증과 같은 규칙)로 교체 (구: 상위 20 RF = 1차와 같은 유전자 집합)
#                PR 양성 = 소수 클래스로 수치·그림 일치 · o1 제자리 반전 제거 (4.11 참조값 반전 해소)
#   [REV-A-260929] 2차(BPWV) 역할 정렬 — 예후 우선순위화 단계로 두고 '가중 vs 동일 가중'으로 평가
#   A-REF      : BPWV-REF 학습 · QC 에서 최종 후보 제외 (후보 가중치가 자기 Cox P 로 정해지지 않게)
#   A-4.9      : 4.9 주 검정 = BPWV 가중 vs 동일 가중(sign logFC) — AUC(DeLong) · C-index(부트스트랩 ΔC), 1차 RF OOF 는 참조
#   A-4/4.5/4.6: 구버전 유래 2차 평가 정리 — 4 벤치마크 중복 집합 제외 · 4.5 LOCO 에 BPWV/동일 가중 점수
#                · 4.6 BPWV 가중치 순열검정(FMS 재배정) 추가, RF 라벨 순열의 2차 중복 제거
#   A-LOCK     : 잠금 검증에 동일 가중 AUC · C-index(BPWV/동일) 열 추가
#   [REV-HYBRID-260929] 2차 = 하이브리드 (생존 축 + 궤적 축)
#   HYBRID     : Final_Master_Score = 0.5 × 생존 축(관측 Cox 근거의 후보 내 순위) + 0.5 × 궤적 축(BPWV-REF 순위), 비율 사전 지정
#                두 축 값을 랭킹 표에 따로 기록 · [LEAK] 은 궤적 축에만 · 궤적 모델 유전자 단위 5-fold CV rho(비순환) 보고
#   HYB-4.9    : 4.9 에 하이브리드 · 궤적 축 · 생존 축 · 동일 가중 비교 (궤적 vs 동일 = 비순환 기여 검정)
#   HYB-4.6    : 4.6 순열 = 궤적 축만 재배정 · 생존 축 고정 (TRAIN 생존 낙관을 상쇄한 조건부 검정)
# ══════════════════════════════════════════════════════════════════════════
RUN_START_TIME <- Sys.time()   # [FIX-A2] 이 시각 이전에 만들어진 검증 파일은 쓰지 않는다
RUN_MR         <- FALSE        # [MR-OFF] OpenGWAS 인증 불가 — MR 미실행 (재개 시 .Renviron 에 OPENGWAS_JWT)

# === [Global Patch v2.1] ===
message("--- 🔧 Activating Global Visualization & Safety Patch ---")
suppressMessages({ library(ggplot2); library(ggrepel); library(stringr); library(pheatmap) })

# 1. PDF 에러 방지 (w, h 인자 허용)
if(!exists("orig_pdf")) orig_pdf <- grDevices::pdf
pdf <- function(file, width, height, w, h, ...) {
  if(!missing(w)) width <- w
  if(!missing(h)) height <- h
  if(missing(width)) width <- 7; if(missing(height)) height <- 7
  orig_pdf(file=file, width=width, height=height, ...)
}

# 2. 히트맵/Enrichment 시각화 자동 보정
if(!exists("orig_pheatmap")) orig_pheatmap <- pheatmap::pheatmap
pheatmap <- function(mat, ...) {
  args <- list(...)
  if(is.null(args$show_rownames)) args$show_rownames <- nrow(mat) <= 80
  do.call(orig_pheatmap, c(list(mat), args))
}

# 3. ggrepel 겹침 방지 설정
try({ update_geom_defaults("text_repel", list(max.overlaps = Inf, box.padding = 0.5)) }, silent=T)
message("✅ Global Patch Applied.")

# 4. ggsave 시 장치 충돌 방지 (안전 장치)
options(device.ask.default = FALSE)

# 5. pheatmap 저장 시 높이 자동 산출 함수 (height 에러 방지용)
calc_hm_height <- function(mat) {
  base_h <- 2
  row_h <- nrow(mat) * 0.15 
  return(max(base_h, min(row_h, 20))) # 최소 2, 최대 20인치 제한
}

# ============================================================
# [PY-OFF 개량6 · 2026-10-12] Python 환경 고정 블록 제거 (reticulate · gbm_py · POT · PyTorch)
#   F04·F05 의 Python 엔진(OTEMR · ABGO)은 수식 통폐합 때 R 구현(F04_WASS = transport::wasserstein1d · F05_KS = ks.test)으로
#   바뀐 뒤 호출되는 곳이 없었다 — 개량5 까지는 로드만 하고 쓰지 않았음 (결과에 영향 없음).
#   이제 파이프라인은 R 만으로 돈다: conda gbm_py 환경 · RETICULATE_PYTHON 설정이 필요 없다.
# ============================================================

### ======================================================================================= ###
### Script 1: 데이터 통합, 병합 및 N vs P 분리 (v26.3 - Ultimate Unified Edition)             ###
### [Part 1-A] 필수 라이브러리 로드 및 저장 경로 설정                                       ###
### ======================================================================================= ###

# --- 0. 필수 라이브러리 로드 ---
message("--- [Part 1-A] 필수 라이브러리 로드 ---")
suppressMessages({
  if (!requireNamespace("BiocManager", quietly = TRUE)) install.packages("BiocManager")
  if (!requireNamespace("writexl", quietly = TRUE)) install.packages("writexl")   # [FIX] write_xlsx
  library(writexl)
  if (!requireNamespace("sva", quietly = TRUE)) BiocManager::install("sva")
  if (!requireNamespace("GEOquery", quietly = TRUE)) BiocManager::install("GEOquery")
  
  library(sva)
  library(tidyverse)
  library(data.table)
  library(GEOquery)
  library(ggplot2)
  library(ggrepel)
})

# Python 패키지 설치 블록 제거됨 (gbm_py env에 conda로 이미 설치 완료)
# 재설치가 필요하면 R 콘솔에서:
#   reticulate::conda_install("gbm_py", packages = "패키지명", channel = "conda-forge")
# --- 1. 최종 결과 저장 경로 설정 (N vs P) ---
# 이 경로에 모든 데이터와 분석 결과가 저장됩니다.
main_output_dir <- "D:/Combined_Analysis_Results_v26_Normal-Recurrence DEG-ML(NR개량r)" 
dir.create(main_output_dir, showWarnings = FALSE)

# Script 1의 데이터 결과물(rds)을 저장할 하위 폴더
data_dir <- file.path(main_output_dir, "0_Base_Data")
dir.create(data_dir, showWarnings = FALSE)

message(paste("--- 결과 저장 루트:", main_output_dir))
message(paste("--- 데이터 저장 폴더:", data_dir))

### ======================================================================================= ###
### [Part 1-B] 통합 로더 함수 정의 (Unified Loaders)                                        ###
### ======================================================================================= ###

# --- 2. 헬퍼 함수: FPKM -> TPM 변환 ---
fpkm_to_tpm <- function(fpkm_matrix) {
  apply(fpkm_matrix, 2, function(sample_fpkm) {
    total_fpkm <- sum(sample_fpkm, na.rm = TRUE)
    if (total_fpkm == 0) return(sample_fpkm)
    return((sample_fpkm / total_fpkm) * 1e6)
  })
}

safe_extract_clinical <- function(df, cohort_name) {
  if ("days_to_new_tumor_event" %in% colnames(df)) {
    df <- df %>% mutate(RFS_Time = as.numeric(days_to_new_tumor_event),
                        RFS_Status = ifelse(!is.na(days_to_new_tumor_event), 1, 0))
  } else if ("PRS_type" %in% colnames(df)) { 
    df <- df %>% mutate(RFS_Status = ifelse(PRS_type == "Recurrent", 1, 0), RFS_Time = NA_real_)
  } else { df <- df %>% mutate(RFS_Time = NA_real_, RFS_Status = NA_real_) }
  
  if ("disease_specific_survival_time" %in% colnames(df)) {
    df <- df %>% mutate(DES_Time = as.numeric(disease_specific_survival_time),
                        DES_Status = as.numeric(disease_specific_event))
  } else { df <- df %>% mutate(DES_Time = NA_real_, DES_Status = NA_real_) }
  return(df)
}

# ══════════════════════════════════════════════════════════════════════════
# [P-19d] 유전자 식별자 정규화 — 모든 로더의 단일 진입점
# 통합형 L466 이식.
#
# Reduce(intersect, ...) 는 문자열 완전일치다. SEPT9 vs SEPTIN9,
# C11orf95 vs ZFTA 가 다른 유전자로 취급되어 교집합에서 조용히 탈락하고,
# 그 손실이 zero-fill 로 은폐된다.
# ══════════════════════════════════════════════════════════════════════════
if (!requireNamespace("HGNChelper", quietly = TRUE)) install.packages("HGNChelper")

SYMBOL_AUDIT <- list()
# ══════════════════════════════════════════════════════════════════════════
# [DB-META] 메타데이터 정규화 — 통합형 harmonize_meta 이식
#   ★발견된 문제★ TCGA(diagnoses.age_at_diagnosis)·CPTAC-3 의 Age 는 '일' 단위,
#     CGGA 는 '년' 단위로 섞여 있었다. CPTAC 로더 주석은 "harmonize_meta 가 년 변환"
#     이라 했으나 11/13-3.5 에는 그 함수가 없었다 → Script 9 다변량 Cox · 노모그램의
#     Age 공변량이 단위 혼재 상태로 적합되었다.
#   처리: Age >130 이면 일→년 · OS 는 일 단위 · 결측 토큰 NA 화 · 결측 유형 4종
#         표준 컬럼(Age · OS_Time)을 정규화값으로 승격하고 원본은 *_orig 로 보존.
#   ★임퓨테이션 없음★ · PatientID 는 건드리지 않는다(FIX-PID 감사 보존).
# ══════════════════════════════════════════════════════════════════════════
HARMON_AGE_DAY_THRESHOLD <- 130
HARMON_PROMOTE <- c("Age", "OS_Time")
HARMON_NA_TOKENS <- c("'--","--","-","","NA","N/A","n/a","NaN","nan","null","NULL",
                      ".","?","#N/A","unknown","not reported","not provided",
                      "[Not Available]","[Unknown]","[Not Applicable]","[Discrepancy]")
HARMON_AUDIT <- list()
.na_clean <- function(x, tokens = HARMON_NA_TOKENS) {
  if (is.null(x)) return(list(value = NULL, n_hit = 0L))
  s   <- trimws(as.character(x))
  hit <- (s %in% tokens) | (tolower(s) %in% tolower(tokens))
  list(value = ifelse(hit | is.na(s), NA_character_, s), n_hit = sum(hit & !is.na(x)))
}
harmonize_meta <- function(m, cohort_tag) {
  m <- as.data.frame(m)
  if (!"Sample" %in% names(m)) m <- tibble::rownames_to_column(m, "Sample")
  aud <- NULL
  .log <- function(col, n_ph, n_uc, n_na, note = "")
    aud <<- rbind(aud, data.frame(Cohort = cohort_tag, Column = col, N_total = nrow(m),
                                  N_placeholder = n_ph, N_unit_converted = n_uc, N_NA_after = n_na,
                                  Note = note, stringsAsFactors = FALSE))
  ## (1) Age → 년 (값으로 판정 — 배치명 하드코딩 없음)
  if ("Age" %in% names(m)) {
    cl <- .na_clean(m$Age); a <- suppressWarnings(as.numeric(cl$value))
    n_uc <- sum(!is.na(a) & a > HARMON_AGE_DAY_THRESHOLD)
    m$Age_years <- ifelse(!is.na(a) & a > HARMON_AGE_DAY_THRESHOLD, round(a / 365.25, 2), a)
    .log("Age", cl$n_hit, n_uc, sum(is.na(m$Age_years)), if (n_uc > 0) "days → years" else "already years")
  } else { m$Age_years <- NA_real_; .log("Age", 0L, 0L, nrow(m), "컬럼 부재") }
  ## (2) 생존 시간 → 일 (0 이하는 유효 생존 아님)
  if ("OS_Time" %in% names(m)) {
    cl <- .na_clean(m$OS_Time); t <- suppressWarnings(as.numeric(cl$value))
    t[!is.na(t) & t <= 0] <- NA_real_
    m$OS_days <- t; m$OS_months <- round(t / 30.44, 2)
    .log("OS_Time", cl$n_hit, 0L, sum(is.na(t)), "unit = days (표준)")
  } else { m$OS_days <- NA_real_; m$OS_months <- NA_real_; .log("OS_Time", 0L, 0L, nrow(m), "컬럼 부재") }
  ## (3) 사건 지표 — 파생만 (로더가 이미 1/0 변환)
  if ("OS_Status" %in% names(m)) {
    cl <- .na_clean(m$OS_Status); s <- cl$value
    m$OS_event <- dplyr::case_when(is.na(s) ~ NA_real_,
                                   grepl("^1$|dead|deceased", s, TRUE) ~ 1,
                                   grepl("^0$|alive|living|censor", s, TRUE) ~ 0,
                                   TRUE ~ suppressWarnings(as.numeric(s)))
    .log("OS_Status", cl$n_hit, 0L, sum(is.na(m$OS_event)), "파생만. 승격 보류")
  } else { m$OS_event <- NA_real_; .log("OS_Status", 0L, 0L, nrow(m), "컬럼 부재") }
  ## (4) 결측 유형 4종 — 임퓨테이션 없음
  m$Has_Survival <- !is.na(m$OS_days) & !is.na(m$OS_event) & m$OS_days > 0
  m$Has_Age      <- !is.na(m$Age_years)
  .no_surv <- all(!m$Has_Survival)
  m$Missing_Type <- dplyr::case_when(
    m$Has_Survival                                ~ "COMPLETE",
    "Group" %in% names(m) & m$Group %in% "Normal" ~ "STRUCTURAL",
    .no_surv                                      ~ "COHORT_LEVEL",
    TRUE                                          ~ "SAMPLE_LEVEL")
  if ("Gender" %in% names(m)) {
    g <- .na_clean(m$Gender)$value
    m$Gender_std <- dplyr::case_when(grepl("^m|male", g, TRUE) & !grepl("^fe", g, TRUE) ~ "Male",
                                     grepl("^f|female", g, TRUE) ~ "Female", TRUE ~ NA_character_)
  }
  ## (5) ★승격★ 표준 컬럼을 정규화값으로 교체 — 하류(Cox · KM · 노모그램)가 정규화본 위에서 돈다
  if ("Age" %in% HARMON_PROMOTE && "Age" %in% names(m)) { m$Age_orig <- m$Age; m$Age <- m$Age_years }
  if ("OS_Time" %in% HARMON_PROMOTE && "OS_Time" %in% names(m)) { m$OS_Time_orig <- m$OS_Time; m$OS_Time <- m$OS_days }
  .log("PROMOTE", 0L, length(HARMON_PROMOTE), 0L, "승격: Age · OS_Time | 원본 *_orig 보존 | OS_Status 보류")
  m$Batch_src <- cohort_tag
  HARMON_AUDIT[[cohort_tag]] <<- aud
  message(sprintf("   [harmon] %-16s n=%4d | Age %s | 생존 %d/%d | %s", cohort_tag, nrow(m),
                  if (any(aud$N_unit_converted > 0 & aud$Column == "Age")) "일→년" else "년",
                  sum(m$Has_Survival), nrow(m), paste(names(table(m$Missing_Type)), collapse = "/")))
  m
}

canonicalize_genes <- function(mat, cohort_tag) {
  raw <- sub("\\s*///.*$", "", trimws(rownames(mat)))
  chk <- suppressWarnings(HGNChelper::checkGeneSymbols(raw, species = "human"))
  new <- ifelse(is.na(chk$Suggested.Symbol), raw, chk$Suggested.Symbol)
  new <- sub("\\s*///.*$", "", new)
  
  n_corr <- sum(!(chk$Approved %in% TRUE) & !is.na(chk$Suggested.Symbol))
  n_unm  <- sum(is.na(chk$Suggested.Symbol))
  
  # ★별칭 해소 후 새로 생긴 중복 → 평균이 아니라 평균발현 최대 행 채택★
  #  두 행이 다른 어노테이션 판본에서 왔다면 한쪽은 저품질 정량이다.
  dup <- unique(new[duplicated(new)]); n_col <- 0L
  if (length(dup)) {
    keep <- rep(TRUE, length(new)); rm_all <- rowMeans(mat, na.rm = TRUE)
    for (g in dup) {
      idx <- which(new == g); keep[setdiff(idx, idx[which.max(rm_all[idx])])] <- FALSE
    }
    n_col <- sum(!keep); mat <- mat[keep, , drop = FALSE]; new <- new[keep]
  }
  rownames(mat) <- new
  
  SYMBOL_AUDIT[[cohort_tag]] <<- data.frame(
    Cohort = cohort_tag, N_input = length(raw),
    Approved = sum(chk$Approved %in% TRUE), Corrected = n_corr,
    Unmapped = n_unm, Collapsed = n_col, N_output = nrow(mat),
    stringsAsFactors = FALSE)
  
  message(sprintf("   [symbol] %s: %d → %d (교정 %d / 미매핑 %d / 병합 %d)",
                  cohort_tag, length(raw), nrow(mat), n_corr, n_unm, n_col))
  mat
}

# ══════════════════════════════════════════════════════════════════════════
# [P-23a] CPTAC-3 로더 의존 함수 (통합형 L308·L825·L833·L879 이식)
#
# 통합형은 CONFIG 객체로 임계값을 관리하나 11-3.5 에는 CONFIG 가 없으므로
# 상수를 직접 지정한다. 값은 통합형 CONFIG$harmon 과 동일하다.
#
# get_gene_length_table / .count_to_linear_tpm_symbol 은 [EXP-DB] 에서 이식했다 (GSE139533 용).
#   CPTAC-3 로더는 tpm_unstranded 를 직접 읽으므로 count→TPM 경로를 안 탄다.
# ══════════════════════════════════════════════════════════════════════════
if (!requireNamespace("data.table", quietly = TRUE)) install.packages("data.table")

SCALE_AUDIT     <- list()
NEWCOHORT_AUDIT <- list()

HARMON_LOG_MAX_THRESHOLD <- 30      # 이 값 미만이면 이미 log 스케일로 판정
HARMON_TPM_TOLERANCE     <- 0.05    # 열합/1e6 이 1±0.05 이면 선형 TPM

# ══════════════════════════════════════════════════════════════════════════
# [P-29] fpkm_to_tpm 중복 정의 제거
#
#  P-23a 가 L118 의 원본과 같은 이름으로 함수를 재정의했고, 나중 정의가
#  이기므로 CGGA 로더(L470)가 의도치 않게 새 버전을 쓰게 되었다.
#
#  두 구현의 차이는 열합 0 처리다.
#    원본  : 그 열을 원본 벡터 그대로 반환 (변환 없음)
#    P-23a : NA_real_ 로 나눠 열 전체가 NA
#
#  CGGA 결과가 조용히 바뀔 수 있으므로 원본(L118)을 살리고 이 정의는 삭제한다.
#  to_log2tpm 은 L118 원본을 호출해도 동작이 동일하다
#  (열합 0 샘플은 .as_linear_tpm 이 미리 제거한다).
# ══════════════════════════════════════════════════════════════════════════

## 입력 스케일 자동 판정 후 log2(x+1)
##   ★이중 로그 방지★ 이미 log 스케일이면 변환하지 않는다.
to_log2tpm <- function(mat, cohort_tag, assume = "auto") {
  mat <- as.matrix(mat)
  cs  <- colSums(mat, na.rm = TRUE)
  med <- suppressWarnings(median(cs, na.rm = TRUE))
  mx  <- suppressWarnings(max(mat, na.rm = TRUE))
  
  is_log <- is.finite(mx)  && mx  <  HARMON_LOG_MAX_THRESHOLD
  is_tpm <- is.finite(med) && abs(med / 1e6 - 1) < HARMON_TPM_TOLERANCE
  
  verdict <- if (assume != "auto") assume else
    if (is_log) "log_already" else if (is_tpm) "tpm_linear" else "fpkm_or_count"
  
  out <- switch(verdict,
                log_already = mat,
                tpm_linear  = log2(mat + 1),
                log2(fpkm_to_tpm(mat) + 1))
  
  SCALE_AUDIT[[cohort_tag]] <<- data.frame(
    Cohort = cohort_tag, Median_colSum = med,
    TPM_ratio = round(med / 1e6, 4), Max_input = round(mx, 2),
    Verdict = verdict,
    Action = switch(verdict, log_already = "변환 없음",
                    tpm_linear = "log2(x+1)", "fpkm_to_tpm -> log2(x+1)"),
    Max_output = round(suppressWarnings(max(out, na.rm = TRUE)), 2),
    stringsAsFactors = FALSE)
  
  message(sprintf("   [scale] %-16s colSum=%.3e (TPM비 %.3f) max=%.1f → %s",
                  cohort_tag, med, med / 1e6, mx, verdict))
  out
}

# ══════════════════════════════════════════════════════════════════════════
# [FIX-UNIT] 단위 선언형 변환 — RNA-seq 코호트는 전부 log2(TPM+1) 로 통일
#   로더마다 제각각이던 log2(x+1) · fpkm_to_tpm · 조건부 log 를 이 함수 하나로 모은다.
#   unit 은 원 파일의 단위를 사람이 선언하고, 함수는 선언과 데이터가 어긋나면 알린다.
#   tpm_universe: TPM 분모를 계산할 유전자 집합 (CGGA 3종 공통 유전자 사용)
#   모든 호출은 SCALE_AUDIT 에 기록된다 (학위 심사용 감사 추적).
# ══════════════════════════════════════════════════════════════════════════
to_log2tpm_declared <- function(mat, cohort_tag, unit = c("TPM", "FPKM"), tpm_universe = NULL) {
  unit <- match.arg(unit)
  mat  <- as.matrix(mat)
  if (!is.null(tpm_universe)) {
    keep <- rownames(mat) %in% tpm_universe
    message(sprintf("   [FIX-UNIT] %s: TPM 분모 유전자 %d / %d (공통 universe)", cohort_tag, sum(keep), nrow(mat)))
    mat <- mat[keep, , drop = FALSE]
  }
  mx <- suppressWarnings(max(mat, na.rm = TRUE))
  if (is.finite(mx) && mx < HARMON_LOG_MAX_THRESHOLD)
    stop(sprintf("[FIX-UNIT] %s: 최댓값 %.2f < %d — 이미 log 스케일로 보임. 이중 log 방지를 위해 중단 (단위 선언 확인)",
                 cohort_tag, mx, HARMON_LOG_MAX_THRESHOLD))
  r <- median(colSums(mat, na.rm = TRUE)) / 1e6
  if (unit == "TPM" && abs(r - 1) > 0.10)
    warning(sprintf("[FIX-UNIT] %s: TPM 선언이나 열합/1e6 중앙값 %.3f — 유전자 부분집합이면 정상, 아니면 단위 확인", cohort_tag, r))
  if (unit == "FPKM" && abs(r - 1) < HARMON_TPM_TOLERANCE)
    warning(sprintf("[FIX-UNIT] %s: FPKM 선언이나 열합이 1e6 (%.3f) — 이미 TPM 일 수 있음", cohort_tag, r))
  out <- to_log2tpm(mat, cohort_tag, assume = if (unit == "TPM") "tpm_linear" else "fpkm_or_count")
  SCALE_AUDIT[[cohort_tag]]$Declared_Unit <<- unit
  SCALE_AUDIT[[cohort_tag]]$TPM_Universe  <<- if (is.null(tpm_universe)) "file genes" else sprintf("shared (%d)", nrow(mat))
  out
}

## 코호트 감사 로그 누적
.nc_log <- function(tag, key, value)
  NEWCOHORT_AUDIT[[tag]] <<- rbind(NEWCOHORT_AUDIT[[tag]],
                                   data.frame(Cohort = tag, Item = key, Value = as.character(value),
                                              stringsAsFactors = FALSE))

## 열 합을 1e6 으로 맞춘다 → to_log2tpm 이 tpm_linear 로 사실대로 판정한다.
##   (부분집합만 읽으면 열합이 1e6 이 아니게 되어 fpkm_or_count 로 오판정된다)
.as_linear_tpm <- function(m) {
  cs  <- colSums(m, na.rm = TRUE)
  bad <- !is.finite(cs) | cs <= 0
  if (any(bad)) {
    message(sprintf("   [tpm] 열합 0 샘플 %d개 제거", sum(bad)))
    m <- m[, !bad, drop = FALSE]; cs <- cs[!bad]
  }
  sweep(m, 2, cs, "/") * 1e6
}

## harmonize_meta 계약 컬럼 채우기
.std_meta <- function(m) {
  for (k in c("OS_Time","OS_Status","Age","RFS_Time","RFS_Status","DES_Time","DES_Status"))
    if (!k %in% colnames(m)) m[[k]] <- NA_real_
  m
}

# ══════════════════════════════════════════════════════════════════════════
# [EXP-DB] count → TPM 경로 이식 (통합형 L846~881)
#   구 방침("이식하지 않는다")을 변경: GSE139533 은 protein_coding raw count 만 공개되어
#   유전자 길이 없이는 TPM 을 만들 수 없다. ★CPM 강등은 금지★ (통합형 원칙 유지)
#   필요 패키지: GenomicFeatures · GenomicRanges · AnnotationDbi ·
#               TxDb.Hsapiens.UCSC.hg38.knownGene · org.Hs.eg.db
# ══════════════════════════════════════════════════════════════════════════
get_gene_length_table <- function(cache = file.path(data_dir, "GeneLength_unionExon_hg38.rds")) {
  if (file.exists(cache)) return(readRDS(cache))
  need <- c("GenomicFeatures", "GenomicRanges", "AnnotationDbi",
            "TxDb.Hsapiens.UCSC.hg38.knownGene", "org.Hs.eg.db")
  miss <- need[!vapply(need, requireNamespace, logical(1), quietly = TRUE)]
  if (length(miss))
    stop("[len] 미설치: ", paste(miss, collapse = ", "),
         " → BiocManager::install(c(\"", paste(miss, collapse = "\",\""), "\")) 후 재실행")
  txdb <- TxDb.Hsapiens.UCSC.hg38.knownGene::TxDb.Hsapiens.UCSC.hg38.knownGene
  ex   <- GenomicFeatures::exonsBy(txdb, by = "gene")
  L    <- sum(GenomicRanges::width(GenomicRanges::reduce(ex)))
  sym  <- AnnotationDbi::mapIds(org.Hs.eg.db::org.Hs.eg.db, names(L), "SYMBOL", "ENTREZID")
  df   <- data.frame(Symbol = unname(sym), Length = as.numeric(L), stringsAsFactors = FALSE)
  df   <- df[!is.na(df$Symbol) & df$Length > 0, ]
  df   <- df[order(-df$Length), ]; df <- df[!duplicated(df$Symbol), ]
  saveRDS(df, cache)
  message(sprintf("   ✓ [len] union-exon 길이표 %d 심볼 (중앙 %.0f bp)", nrow(df), median(df$Length)))
  df
}

## raw count(심볼 행) → 선형 TPM. ★길이 없이는 진행하지 않는다★
.count_to_linear_tpm_symbol <- function(cnt, tag, min_cov = 0.70) {
  lt  <- get_gene_length_table()
  hit <- match(rownames(cnt), lt$Symbol)
  cov <- mean(!is.na(hit))
  .nc_log(tag, "GeneLength_Coverage", sprintf("%.3f", cov))
  .nc_log(tag, "Genes_Dropped_NoLength", sum(is.na(hit)))
  message(sprintf("   [tpm] %s 길이 매칭 %d/%d (%.1f%%)", tag, sum(!is.na(hit)), nrow(cnt), 100 * cov))
  if (cov < min_cov)
    stop(sprintf("[%s] 길이 매칭 %.1f%% < %.0f%% — CPM 강등은 금지한다.", tag, 100 * cov, 100 * min_cov))
  .as_linear_tpm(cnt[!is.na(hit), , drop = FALSE] / (lt$Length[hit[!is.na(hit)]] / 1000))
}

# ══════════════════════════════════════════════════════════════════════════
# [P-23b] CPTAC-3 GBM 로더 (통합형 L895~L1055 이식)
#
#  ★배치는 단일 "CPTAC3" 로 유지★
#    정상을 별도 배치로 분리하면 그 배치에 Normal 만 남아 ComBat 설계행렬
#    rank 가 떨어진다. CGGA_Normal_20 에서 이미 겪은 문제다 (P-16-pre 참조).
#  ★sample sheet 필수★ 매니페스트에는 환자 ID 가 없다. 없으면 primary 폴더와
#    recurrence 폴더의 동일 환자를 알 수 없고 누수 검사가 무력화된다.
#  ★통합형 원문 대비 변경점은 반환부 Cohort_ID 추가 1곳뿐★
# ══════════════════════════════════════════════════════════════════════════
load_cptac3_unified <- function(path, batch_name = "CPTAC3",
                                grade_gate = TRUE, idh_file = NULL,
                                keep_na_idh = if (exists("KEEP_NA_IDH")) KEEP_NA_IDH else FALSE) {
  message("\n--- (Loading) CPTAC-3 GBM (GDC STAR-Counts) ---")
  
  ## ── (1) sample sheet ─────────────────────────────────────────────────────
  ss <- list.files(path, pattern = "^gdc_sample_sheet.*\\.tsv$",
                   recursive = TRUE, full.names = TRUE)
  if (!length(ss))
    stop("[CP] gdc_sample_sheet.tsv 없음. GDC 카트에서 Sample Sheet 를 내려받아 ",
         path, " 아래에 둘 것. 매니페스트만으로는 환자 매핑이 불가능하다.")
  ## 5개 이상 존재할 수 있다. ss[1] 은 비결정적이므로 전부 합친다.
  sm <- data.table::rbindlist(lapply(ss, data.table::fread), fill = TRUE) |> as.data.frame()
  message(sprintf("   [CP] sample sheet %d개 병합 → %d행", length(ss), nrow(sm)))
  .col <- function(p) { k <- grep(p, colnames(sm), value = TRUE, ignore.case = TRUE)[1]; k }
  k_f <- .col("^File ID$|^file_id$");     k_c <- .col("^Case ID$|^case_id$")
  k_s <- .col("^Sample ID$");             k_t <- .col("^Sample Type$|^Tissue Type$")
  k_d <- .col("^Tumor Descriptor$");      k_p <- .col("^Specimen Type$")
  if (is.na(k_f) || is.na(k_c) || (is.na(k_t) && is.na(k_d)))
    stop("[CP] sample sheet 컬럼 인식 실패: ", paste(colnames(sm), collapse = ", "))
  sm <- sm[!duplicated(sm[[k_f]]), ]
  message(sprintf("   ✓ [CP] sample sheet %d개 → 고유 File ID %d개", length(ss), nrow(sm)))
  
  ## Solid Tissue 강제 — 혈액 유래가 Normal 로 섞이는 경로 차단
  if (!is.na(k_p)) {
    ns <- !grepl("Solid Tissue", sm[[k_p]], ignore.case = TRUE)
    if (any(ns)) { message(sprintf("   ⚠ [CP] Solid Tissue 아님 %d개 제거", sum(ns)))
      sm <- sm[!ns, ] }
  }
  .ty <- if (!is.na(k_t)) as.character(sm[[k_t]]) else rep(NA_character_, nrow(sm))
  .de <- if (!is.na(k_d)) as.character(sm[[k_d]]) else rep(NA_character_, nrow(sm))
  sm$.Group <- dplyr::case_when(
    grepl("Normal",               .ty, TRUE)                        ~ "Normal",
    grepl("Recurren",             paste(.ty, .de), TRUE)            ~ "Recurrence",
    # [FIX-CP-META] Tissue Type 은 Tumor/Normal 뿐이라 아래 Primary 규칙이
    #   Metastatic 까지 흡수한다. Descriptor 기준으로 먼저 분리한다.
    grepl("Metastatic",           .de, TRUE)                        ~ "Other",
    grepl("Primary|Tumor",        paste(.ty, .de), TRUE)            ~ "Primary",
    TRUE                                                            ~ "Other")
  
  ## ── (2) 임상 (OS) ────────────────────────────────────────────────────────
  cf <- list.files(path, pattern = "^clinical\\.tsv$", recursive = TRUE, full.names = TRUE)
  clin <- NULL
  if (length(cf)) {
    cl <- data.table::fread(cf[1], data.table = FALSE, na.strings = c("", "NA", "'--"))
    g <- function(p) { k <- grep(p, colnames(cl), value = TRUE, ignore.case = TRUE)[1]
    if (is.na(k)) rep(NA_character_, nrow(cl)) else as.character(cl[[k]]) }
    n <- function(p) suppressWarnings(as.numeric(g(p)))
    id <- g("cases\\.submitter_id|^submitter_id"); vs <- g("vital_status")
    dd <- n("days_to_death"); lf <- n("days_to_last_follow")
    ag <- n("diagnoses\\.age_at_diagnosis"); if (all(is.na(ag))) ag <- n("age_at_index")
    gr <- g("tumor_grade");  dx <- g("primary_diagnosis")
    ## ★GBM 한정★ clinical.tsv 는 CPTAC-3 전체(범암종)다. 먼저 거르지 않으면
    ##   이후의 모든 카운트(등급 게이트·OS 사건)가 다른 암종 숫자가 된다.
    .site <- g("primary_site"); .dt <- g("disease_type")
    .gbm <- (grepl("brain|nervous|cerebr", .site, TRUE) | grepl("glio", .dt, TRUE)) &
      grepl("glioblastoma", dx, TRUE)
    message(sprintf("   [CP] clinical.tsv %d행 → GBM %d행", length(id), sum(.gbm, na.rm = TRUE)))
    if (!any(.gbm, na.rm = TRUE)) stop("[CP] GBM 0행 — primary_diagnosis 값 확인: ",
                                       paste(utils::head(unique(dx), 5), collapse = " | "))
    id <- id[.gbm]; vs <- vs[.gbm]; dd <- dd[.gbm]; lf <- lf[.gbm]
    ag <- ag[.gbm]; gr <- gr[.gbm]; dx <- dx[.gbm]
    dead <- grepl("dead|decease", vs, TRUE); alive <- grepl("alive", vs, TRUE)
    ## ★사망인데 days_to_death 결측이면 OS_Time = NA★
    ##   last_follow_up 대입은 사건-검열 시간을 어긋나게 해 Cox 를 왜곡한다.
    ost <- rep(NA_real_, length(id))
    ok_d <- dead & is.finite(dd) & dd > 0; ok_a <- alive & is.finite(lf) & lf > 0
    ost[ok_d] <- dd[ok_d]; ost[ok_a] <- lf[ok_a]
    if (sum(dead & !ok_d))
      message(sprintf("   ⚠ [CP] 사망·days_to_death 결측 %d행 → OS 제외", sum(dead & !ok_d)))
    clin <- data.frame(PatientID = id, OS_Time = ost,
                       OS_Status = ifelse(dead, 1, ifelse(alive, 0, NA_real_)),
                       Age = ag, Grade = gr, Dx = dx, stringsAsFactors = FALSE)
    clin <- clin[!duplicated(clin$PatientID), ]
    .nc_log(batch_name, "Cox_Events_available", sum(clin$OS_Status == 1 & !is.na(clin$OS_Time),
                                                    na.rm = TRUE))
    message(sprintf("   [CP] 임상 %d명 | OS 사건 %d건", nrow(clin),
                    sum(clin$OS_Status == 1 & !is.na(clin$OS_Time), na.rm = TRUE)))
    if (grade_gate && any(grepl("^G[123]$", clin$Grade))) {
      low <- grepl("^G[123]$", clin$Grade)
      message(sprintf("   ★[CP] G1~G3 %d명 배제★", sum(low)))
      clin <- clin[!low, ]
    }
    if (!is.null(idh_file) && file.exists(idh_file)) {
      it <- data.table::fread(idh_file, data.table = FALSE)
      mt <- it$PatientID[grepl("^MT$|mut",  it$IDH, ignore.case = TRUE)]
      wt <- it$PatientID[grepl("^WT$|wild", it$IDH, ignore.case = TRUE)]
      # [FIX-IDH] TCGA·CGGA 와 동일 기준 — 확정 mutant 만 배제, 미상은 keep_na_idh 에 따름
      #   (구 P-27 은 "TCGA·CGGA 가 미상을 배제" 를 전제했으나 FIX-IDH-NA 이후 사실이 아님)
      #   실측(CPTAC3_IDH.tsv): MT 16 · WT 177 · Unknown 8 (전체 201)
      .drop_mt <- sum(clin$PatientID %in% mt)
      .n_un    <- sum(!clin$PatientID %in% c(mt, wt))
      .keep_na <- isTRUE(keep_na_idh)
      message(sprintf("   ★[CP] IDH-mutant %d명 배제 · 미상 %d명 %s★", .drop_mt, .n_un,
                      if (.keep_na) "잔존 (keep_na_idh=TRUE)" else "배제 (keep_na_idh=FALSE)"))
      clin <- clin[!clin$PatientID %in% mt & (clin$PatientID %in% wt | .keep_na), ]
    } else message("   ⚠ [CP] IDH 정보 없음 — IDH 게이트 미적용. 논문 한계로 공시할 것")
  } else message("   ⚠ [CP] clinical.tsv 없음 → OS/Age 전량 NA. Cox 기여 0")
  
  ## ── (3) 발현 ─────────────────────────────────────────────────────────────
  fl <- list.files(path, pattern = "star_gene_counts\\.tsv$",
                   recursive = TRUE, full.names = TRUE)
  if (!length(fl)) stop("[CP] STAR-Counts 파일 0개: ", path)
  message(sprintf("   [CP] counts 파일 %d개 읽기...", length(fl)))
  read1 <- function(f) {
    d <- data.table::fread(f, skip = "gene_id",
                           select = c("gene_id", "tpm_unstranded"), data.table = FALSE)
    d <- d[!grepl("^N_", d$gene_id) & !grepl("_PAR_Y$", d$gene_id), ]   # 요약행·PAR_Y 제거
    setNames(as.numeric(d$tpm_unstranded), sub("\\..*$", "", d$gene_id))
  }
  lst <- lapply(fl, read1); names(lst) <- basename(dirname(fl))   # 폴더명 = File UUID
  gcom <- Reduce(intersect, lapply(lst, names))
  if (length(gcom) < 10000) stop(sprintf("[CP] ENSG 교집합 %d — STAR 판본 불일치", length(gcom)))
  mat <- vapply(lst, function(v) v[gcom], numeric(length(gcom))); rownames(mat) <- gcom
  
  ## ENSG → 심볼 (첫 파일의 gene_name 열 = GENCODE v36, TCGA 와 동일 기준)
  gm <- data.table::fread(fl[1], skip = "gene_id",
                          select = c("gene_id", "gene_name"), data.table = FALSE)
  gm <- gm[!grepl("^N_", gm$gene_id) & !grepl("_PAR_Y$", gm$gene_id) & nzchar(gm$gene_name), ]
  map <- setNames(gm$gene_name, sub("\\..*$", "", gm$gene_id))
  keep <- rownames(mat) %in% names(map)
  mat  <- mat[keep, , drop = FALSE]; rownames(mat) <- unname(map[rownames(mat)])
  
  mat      <- .as_linear_tpm(mat)                      # 부분집합 → 1e6 재정규화
  expr_log <- to_log2tpm(mat, batch_name)              # auto → tpm_linear 로 기록
  expr_log <- canonicalize_genes(expr_log, batch_name) # 중복 축약은 전 코호트 단일 규칙
  
  ## ── (4) 메타 ─────────────────────────────────────────────────────────────
  mi <- match(colnames(expr_log), sm[[k_f]])
  if (any(is.na(mi))) {
    message(sprintf("   ⚠ [CP] sample sheet 미등재 %d개 제거", sum(is.na(mi))))
    expr_log <- expr_log[, !is.na(mi), drop = FALSE]; mi <- mi[!is.na(mi)]
  }
  meta_df <- data.frame(
    Sample    = colnames(expr_log),
    Group     = sm$.Group[mi],
    PatientID = sub(",.*$", "", as.character(sm[[k_c]][mi])),
    Tissue    = ifelse(sm$.Group[mi] == "Normal", "Normal_brain", "Tumor_tissue"),
    Batch     = batch_name, stringsAsFactors = FALSE)
  if (!is.null(clin)) {
    ci <- match(meta_df$PatientID, clin$PatientID)
    meta_df$OS_Time <- clin$OS_Time[ci]; meta_df$OS_Status <- clin$OS_Status[ci]
    meta_df$Age <- clin$Age[ci]                       # 일 단위 → harmonize_meta 가 년 변환
    ## [FIX-CP3] 정상 뇌조직 공여자는 GBM 진단 기록이 없어 임상표에 안 잡힌다.
    ##   생존 정보가 애초에 필요 없는 표본이므로 임상 게이트에서 면제한다.
    keep2 <- !is.na(ci) | meta_df$Group == "Normal"
    if (any(!keep2)) message(sprintf("   [CP] 임상 게이트 탈락 %d샘플 제거", sum(!keep2)))
  } else keep2 <- rep(TRUE, nrow(meta_df))
  keep2 <- keep2 & meta_df$Group %in% c("Normal", "Primary", "Recurrence")
  expr_log <- expr_log[, keep2, drop = FALSE]; meta_df <- meta_df[keep2, , drop = FALSE]
  ## [FIX-CP5] ★Sample 컬럼을 남기지 않는다★ 다른 로더는 column_to_rownames 로
  ##   컬럼을 없애면서 rownames 를 만든다. cptac3 만 컬럼이 남아 12열이 되었고,
  ##   GATE 의 rownames_to_column("Sample") 이 이름 충돌로 죽었다.
  meta_df <- .std_meta(meta_df)
  rownames(meta_df) <- meta_df$Sample
  meta_df$Sample <- NULL
  
  ## ── (5) 요약 ─────────────────────────────────────────────────────────────
  pt <- table(meta_df$PatientID, meta_df$Group)
  npair <- if (all(c("Primary","Recurrence") %in% colnames(pt)))
    sum(pt[, "Primary"] > 0 & pt[, "Recurrence"] > 0) else 0
  .nc_log(batch_name, "N_Sample", ncol(expr_log))
  .nc_log(batch_name, "N_Patient", length(unique(meta_df$PatientID)))
  .nc_log(batch_name, "Paired_PR_Patients", npair)
  .nc_log(batch_name, "Group_Table",
          paste(names(table(meta_df$Group)), as.integer(table(meta_df$Group)),
                sep = "=", collapse = " · "))
  message(sprintf("   -> CPTAC3 Loaded: %d samples / %d patients | %s | 원발-재발 쌍 %d명",
                  ncol(expr_log), length(unique(meta_df$PatientID)),
                  paste(names(table(meta_df$Group)), as.integer(table(meta_df$Group)),
                        sep = "=", collapse = " · "), npair))
  # [P-19e] Cohort_ID 추가 — COHORT_PLAN 역할 배정에 필요
  meta_df$Cohort_ID <- "cptac3"
  list(expr = expr_log, meta = meta_df)
}

# --- 3-1. [Unified] TCGA 통합 로더 ---
load_tcga_data_unified <- function(path, target_groups = c("Normal", "Primary", "Recurrence"),
                                   who2021_gate = TRUE, keep_na_idh = FALSE) {
  message("\n--- (Loading) TCGA-GBM 데이터 처리 중 (Unified Loader) ---")
  
  # 파일 경로 정의
  f_pri <- file.path(path, "TCGA-GBM_combined_TPM_wide(primary)(sample_as_rows).tsv")
  f_nor <- file.path(path, "TCGA-GBM_combined_TPM_wide(not applicated)(sample_as_rows).tsv")
  f_rec <- file.path(path, "TCGA-GBM_combined_TPM_wide(recurrence)(sample_as_rows).tsv")
  f_cli <- file.path(path, "clinical.tsv")
  f_fol <- file.path(path, "follow_up.tsv")
  f_smp <- file.path(path, "gdc_sample_sheet.all.tsv")
  
  # 데이터 로드 (요청한 그룹 파일만 로드)
  df_list <- list()
  
  # Primary 로드
  if("Primary" %in% target_groups && file.exists(f_pri)) {
    df_list$pri <- fread(f_pri) %>% as_tibble() %>% mutate(Group = "Primary")
  }
  # Normal 로드
  if("Normal" %in% target_groups && file.exists(f_nor)) {
    df_list$nor <- fread(f_nor) %>% as_tibble() %>% mutate(Group = "Normal")
  }
  # Recurrence 로드
  if("Recurrence" %in% target_groups && file.exists(f_rec)) {
    df_list$rec <- fread(f_rec) %>% as_tibble() %>% mutate(Group = "Recurrence")
  }
  
  if(length(df_list) == 0) stop("TCGA 파일 경로를 확인하거나 target_groups를 설정하세요.")
  
  # 통합
  df_all <- bind_rows(df_list) %>% filter(!is.na(Sample))
  
  # Clinical Mapping
  sample_sheet <- fread(f_smp) %>% as_tibble()
  map_id <- sample_sheet %>% 
    mutate(Clean_ID = str_remove(`File Name`, "\\.rna_seq\\.augmented_star_gene_counts\\.tsv$")) %>%
    dplyr::select(Clean_ID, Patient_ID = `Case ID`) %>%
    mutate(Patient_ID_short = str_sub(Patient_ID, 1, 12)) %>% 
    distinct(Clean_ID, .keep_all = TRUE)
  
  follow_up <- fread(f_fol) %>% as_tibble() %>%
    dplyr::select(Patient_ID=`cases.submitter_id`, days=`follow_ups.days_to_follow_up`) %>%
    filter(!is.na(days)) %>% group_by(Patient_ID) %>% slice_max(days, n=1) %>% ungroup() %>% 
    distinct(Patient_ID, .keep_all=T)
  
  clinical <- fread(f_cli) %>% as_tibble() %>%
    dplyr::select(Patient_ID=`cases.submitter_id`, d_death=`demographic.days_to_death`, 
                  status=`demographic.vital_status`, age=`diagnoses.age_at_diagnosis`,
                  any_of(c("days_to_new_tumor_event", "disease_specific_survival_time", "disease_specific_event"))) %>%
    distinct(Patient_ID, .keep_all=T)
  
  clin_merged_raw <- clinical %>% left_join(follow_up, by="Patient_ID") %>%
    mutate(OS_Time = ifelse(status=="Dead", d_death, days), 
           OS_Status = ifelse(status=="Dead", 1, 0)) %>%
    # 여기서 safe_extract_clinical 함수를 호출합니다.
    safe_extract_clinical(cohort_name = "TCGA") %>%
    dplyr::select(Patient_ID_short=Patient_ID, 
                  OS_Time, OS_Status, 
                  RFS_Time, RFS_Status, # 추가됨
                  DES_Time, DES_Status, # 추가됨
                  Age=age)
  
  # Matrix & Meta 처리
  mat <- df_all %>% dplyr::select(Sample, where(is.numeric)) %>% 
    distinct(Sample, .keep_all=T) %>% column_to_rownames("Sample") %>% t()
  mat <- to_log2tpm_declared(mat, "TCGA-GBM", unit = "TPM")   # [FIX-UNIT]
  
  meta <- df_all %>% dplyr::select(Sample, Group) %>% distinct(Sample, .keep_all=T) %>%
    left_join(map_id, by=c("Sample"="Clean_ID")) %>%
    left_join(clin_merged_raw, by="Patient_ID_short") %>%
    dplyr::select(Sample, Group, Patient_ID_short,
                  OS_Time, OS_Status, RFS_Time, RFS_Status, DES_Time, DES_Status, Age)
  
  # ══════════════════════════════════════════════════════════════════════════
  # [P-25] WHO 2021 게이트 — TCGA
  #
  #  TCGA-GBM 은 프로젝트 자체가 교모세포종이므로 조직학 게이트는 불필요하다.
  #  등급(rds 의 Grade 열)과 IDH 만 적용한다.
  #
  #  ★Normal 은 면제★ 정상 뇌조직 공여자는 진단·IDH 기록이 없다.
  #    통합형 L636 과 동일 규약: Group == "Normal" 은 무조건 통과.
  #
  #  keep_na_idh = FALSE → IDH 미상도 배제 (확정 사항)
  # ══════════════════════════════════════════════════════════════════════════
  if (isTRUE(who2021_gate)) {
    .idh_path <- file.path(path, "TCGA_IDH_status_from_MAF.rds")
    if (!file.exists(.idh_path))
      stop("[FATAL] TCGA_IDH_status_from_MAF.rds 없음: ", .idh_path,
           "\n  who2021_gate = FALSE 로 끄거나 파일을 준비하십시오.")
    tcga_idh <- readRDS(.idh_path)
    stopifnot(all(c("Patient_ID_short", "IDH_status") %in% colnames(tcga_idh)))
    
    .n0 <- nrow(meta)
    meta <- meta %>% left_join(tcga_idh, by = "Patient_ID_short")
    
    .keep_grade <- if ("Grade" %in% colnames(meta))
      (meta$Group == "Normal") | is.na(meta$Grade) | grepl("IV|^4$", meta$Grade)
    else rep(TRUE, nrow(meta))
    
    .keep_idh <- (meta$Group == "Normal") |
      (!is.na(meta$IDH_status) & meta$IDH_status == "Wildtype") |
      (isTRUE(keep_na_idh) & is.na(meta$IDH_status))
    
    message(sprintf("   [WHO2021-TCGA] 등급 배제 %d · IDH 배제 %d (미상 %d, keep_na=%s)",
                    sum(!.keep_grade), sum(!.keep_idh),
                    sum(is.na(meta$IDH_status) & meta$Group != "Normal"), keep_na_idh))
    
    meta <- meta[.keep_grade & .keep_idh, , drop = FALSE]
    message(sprintf("   ★[WHO2021-TCGA] %d → %d 샘플★", .n0, nrow(meta)))
    print(table(meta$Group))
    
    if (nrow(meta) < 50)
      stop(sprintf("[FATAL] TCGA 게이트 후 %d 샘플. 임계값을 재검토하십시오.", nrow(meta)))
  }
  
  meta <- meta %>%
    dplyr::select(Sample, Group, PatientID = Patient_ID_short,   # [FIX-PID-TCGA] 환자 키 보존
                  OS_Time, OS_Status, RFS_Time, RFS_Status, DES_Time, DES_Status, Age)
  
  common <- intersect(colnames(mat), meta$Sample)
  message(paste("   -> TCGA Loaded:", length(common), "samples (", paste(unique(meta$Group), collapse=","), ")"))
  
  mat <- canonicalize_genes(mat, "TCGA-GBM")                      # [P-19e]
  list(expr = mat[, common], 
       meta = meta %>% filter(Sample %in% common) %>%
         mutate(Batch = "TCGA-GBM", Cohort_ID = "tcga") %>%  # [P-14]
         column_to_rownames("Sample"))
}

# --- 3-2. [Unified] CGGA 통합 로더 ---
load_cgga_data_unified <- function(path, fpkm_file_name, clinical_file_name, batch_name,
                                   target_groups = c("Normal", "Primary", "Recurrence"),
                                   who2021_gate = TRUE, keep_na_idh = FALSE) {
  message(paste("\n--- (Loading)", batch_name, "데이터 처리 중 (Unified Loader) ---"))
  
  # 1. Expression Load
  fpkm_path <- file.path(path, fpkm_file_name)
  if(!file.exists(fpkm_path)) stop(paste("File not found:", fpkm_path))
  
  raw_expr <- fread(fpkm_path, header = TRUE)
  colnames(raw_expr)[1] <- "Gene_Symbol"
  raw_expr <- raw_expr[!is.na(Gene_Symbol) & Gene_Symbol != ""]
  raw_expr <- raw_expr[!duplicated(Gene_Symbol)]
  
  mat_data <- as.matrix(raw_expr[, -1, with=FALSE])
  rownames(mat_data) <- raw_expr$Gene_Symbol
  
  # [FIX-UNIT] FPKM → TPM (CGGA 3종 공통 유전자 분모) → log2
  expr_log <- to_log2tpm_declared(mat_data, batch_name, unit = "FPKM",
                                  tpm_universe = if (exists("CGGA_TPM_UNIVERSE")) CGGA_TPM_UNIVERSE else NULL)
  
  # 2. Clinical & Strict Grouping
  cli_path <- file.path(path, clinical_file_name)
  if(!file.exists(cli_path)) stop(paste("Clinical not found:", cli_path))
  
  raw_cli <- fread(cli_path, header = TRUE)
  colnames(raw_cli)[1] <- "Sample"
  
  #  [수정됨] 컬럼 자동 감지 로직 적용 (하드코딩 에러 방지)
  # ══════════════════════════════════════════════════════════════════════════
  # [FIX-CGGA-HIST] 조직학 컬럼 우선순위 명시
  #
  #  기존 grep("Histology|PRS_type", ...)[1] 은 정규식 순서가 아니라
  #  컬럼 순서로 반환한다. CGGA 임상파일은
  #    CGGA_ID · PRS_type · Histology · Grade · ...
  #  순서라 PRS_type 이 먼저 잡혔다.
  #
  #  PRS_type 은 Primary/Recurrent/Secondary 값이라 ^GBM$ 정규식이 0을 반환한다.
  #  → WHO 2021 조직학 게이트가 전량 탈락 (실측: 321 → 0)
  #
  #  Histology 를 우선하고, 없을 때만 PRS_type 으로 대체한다.
  # ══════════════════════════════════════════════════════════════════════════
  hist_col <- grep("^Histology$", colnames(raw_cli), value=TRUE, ignore.case=TRUE)[1]
  if (is.na(hist_col))
    hist_col <- grep("Histology", colnames(raw_cli), value=TRUE, ignore.case=TRUE)[1]
  if (is.na(hist_col))
    hist_col <- grep("PRS_type",  colnames(raw_cli), value=TRUE, ignore.case=TRUE)[1]
  if (is.na(hist_col)) hist_col <- colnames(raw_cli)[2]
  
  if (isTRUE(who2021_gate) && !grepl("Histology", hist_col, ignore.case = TRUE))
    stop("[FATAL] ", batch_name,
         " 조직학 컬럼을 찾지 못했습니다 (선택된 컬럼: ", hist_col, ").\n",
         "  WHO 2021 조직학 게이트는 Histology 컬럼이 필수입니다.\n",
         "  임상파일 컬럼: ", paste(colnames(raw_cli), collapse = ", "))
  
  os_col <- grep("^OS$|OS_Time|survival", colnames(raw_cli), value=TRUE, ignore.case=TRUE)[1]
  censor_col <- grep("Censor|status|vital", colnames(raw_cli), value=TRUE, ignore.case=TRUE)[1]
  
  # ══════════════════════════════════════════════════════════════════════════
  # [P-26a] WHO 2021 3중 게이트 — 판정 열 준비
  #
  #  ★조직학 게이트가 핵심★ CGGA-693 은 693명 중 GBM/rGBM 이 249명뿐이고
  #    나머지 444명은 저등급 신경교종이다. 그중 IDH-wt 가 66명이므로
  #    IDH 게이트만으로는 걸러지지 않는다.
  #
  #  ★sGBM 배제★ WHO 2021 에서 secondary GBM 은 IDH-mutant astrocytoma
  #    grade 4 로 재분류되었다. 조직학 라벨을 우선하므로 IDH-wt 인 sGBM 도 배제.
  #    (CGGA-325 의 sGBM 30명 중 IDH-wt 9명 포함)
  #
  #  ★순서 주의★ 기존 Group 판정의 "second" 정규식이 sGBM 을 Recurrence 로
  #    잡을 수 있으므로, case_when 맨 앞에서 먼저 Excluded 처리한다.
  # ══════════════════════════════════════════════════════════════════════════
  .idh_col   <- grep("IDH",     colnames(raw_cli), value = TRUE, ignore.case = TRUE)[1]
  .grade_col <- grep("^Grade$", colnames(raw_cli), value = TRUE, ignore.case = TRUE)[1]
  
  if (isTRUE(who2021_gate)) {
    if (is.na(.idh_col))
      stop("[FATAL] ", batch_name, " 임상파일에 IDH 컬럼 없음: ",
           paste(colnames(raw_cli), collapse = ", "))
    if (is.na(.grade_col))
      stop("[FATAL] ", batch_name, " 임상파일에 Grade 컬럼 없음")
    message(sprintf("   [WHO2021-%s] IDH='%s' Grade='%s' Hist='%s'",
                    batch_name, .idh_col, .grade_col, hist_col))
  }
  
  # [FIX-SGBM 개량6] 이차성 GBM 배제를 명시 (조직학 sGBM 또는 PRS_type Secondary) · 배제 수는 걸러지기 전 원 임상표에서 센다
  #   개량5 로그의 'sGBM 배제 0' 은 이미 빠진 뒤에 센 값이었다 (10/12 진단: CGGA325 Secondary 30개는 게이트 전에 정상 배제됨)
  .pc_prs     <- grep("PRS_type", colnames(raw_cli), value = TRUE, ignore.case = TRUE)[1]
  .sgbm_raw   <- grepl("^sGBM$", trimws(as.character(raw_cli[[hist_col]])), ignore.case = TRUE) |
    (if (!is.na(.pc_prs)) grepl("^Secondary", trimws(as.character(raw_cli[[.pc_prs]])), ignore.case = TRUE) else FALSE)
  .n_sgbm_raw <- sum(.sgbm_raw, na.rm = TRUE)
  if (isTRUE(who2021_gate))
    message(sprintf("   [WHO2021-%s] 원 임상표 %d명 · 이차성(sGBM · PRS_type Secondary) %d명 배제", batch_name, nrow(raw_cli), .n_sgbm_raw))
  sample_meta <- raw_cli %>% as_tibble() %>%
    filter(!is.na(Sample)) %>% distinct(Sample, .keep_all = TRUE) %>%
    mutate(Target_Hist = .[[hist_col]]) %>%
    mutate(
      # ── 게이트 판정용 파생 열 ──
      .hist_raw   = as.character(Target_Hist),
      .grade_raw  = if (!is.na(.grade_col)) as.character(.[[.grade_col]]) else NA_character_,
      .idh_raw    = if (!is.na(.idh_col))   as.character(.[[.idh_col]])   else NA_character_,
      .prs_raw    = if (!is.na(.pc_prs))    as.character(.[[.pc_prs]])    else NA_character_,   # [FIX-SGBM]
      
      # ① 조직학: sGBM 을 먼저 식별한 뒤 GBM / rGBM 만 통과
      .is_sGBM    = grepl("^sGBM$", .hist_raw, ignore.case = TRUE) | grepl("^Secondary", .prs_raw, ignore.case = TRUE),   # [FIX-SGBM]
      .is_GBM     = grepl("^GBM$|^rGBM$", .hist_raw, ignore.case = TRUE),
      
      # ② 등급: WHO IV 만
      .is_gradeIV = grepl("IV|^4$", .grade_raw),
      
      # ③ IDH: Wildtype 만
      .idh_class  = case_when(
        is.na(.idh_raw) | .idh_raw %in% c("", "NA", "Unknown", "NOS") ~ "Unknown",
        grepl("wild", .idh_raw, ignore.case = TRUE)                   ~ "Wildtype",
        grepl("mut",  .idh_raw, ignore.case = TRUE)                   ~ "Mutant",
        TRUE                                                           ~ "Unknown"),
      
      # Grade(등급) 및 Target_Hist 필드가 NA인 경우를 방어
      Group = case_when(
        isTRUE(who2021_gate) & .is_sGBM ~ "Excluded",
        str_detect(coalesce(Target_Hist, ""), regex("recurr|rGBM|relapse|second", ignore_case = TRUE)) ~ "Recurrence",
        str_detect(coalesce(Target_Hist, ""), regex("Normal|Control", ignore_case = TRUE)) ~ "Normal",
        str_detect(coalesce(Target_Hist, ""), regex("primary|de novo|^pGBM", ignore_case = TRUE)) ~ "Primary",
        str_detect(coalesce(as.character(Grade), ""), "IV|4") & !str_detect(coalesce(Target_Hist, ""), regex("recurr|second", ignore_case=T)) ~ "Primary",
        TRUE ~ "Excluded"
      ),
      OS_Status = ifelse(str_detect(as.character(.[[censor_col]]), "1|Dead|dead"), 1, 0),
      OS_Time = as.numeric(.[[os_col]])
    ) %>%
    # [수정된 부분] 여기서 함수를 통과시킵니다.
    safe_extract_clinical(cohort_name = "CGGA") %>% 
    filter(Group %in% target_groups)
  
  # ══════════════════════════════════════════════════════════════════════════
  # [P-26b] 3중 게이트 적용
  #  Normal 은 임상 기록이 없으므로 면제 (CGGA_Normal_20 은 별도 로더).
  #  keep_na_idh = FALSE → IDH 미상도 배제 (확정 사항)
  # ══════════════════════════════════════════════════════════════════════════
  if (isTRUE(who2021_gate)) {
    .n0 <- nrow(sample_meta)
    .keep_idh <- sample_meta$.idh_class == "Wildtype" |
      (isTRUE(keep_na_idh) & sample_meta$.idh_class == "Unknown")
    .pass <- (sample_meta$Group == "Normal") |
      (sample_meta$.is_GBM & sample_meta$.is_gradeIV & .keep_idh)
    .pass[is.na(.pass)] <- FALSE
    
    message(sprintf("   [WHO2021-%s] 조직학 GBM/rGBM %d · sGBM 배제 %d · 등급IV %d · IDH-wt %d · 미상 %d",
                    batch_name,
                    sum(sample_meta$.is_GBM,     na.rm = TRUE),
                    .n_sgbm_raw,   # [FIX-SGBM] 걸러지기 전에 센 값
                    sum(sample_meta$.is_gradeIV, na.rm = TRUE),
                    sum(sample_meta$.idh_class == "Wildtype", na.rm = TRUE),
                    sum(sample_meta$.idh_class == "Unknown",  na.rm = TRUE)))
    message(sprintf("   ★[WHO2021-%s] %d → %d 샘플 (keep_na_idh=%s)★",
                    batch_name, .n0, sum(.pass), keep_na_idh))
    
    sample_meta <- sample_meta[.pass, , drop = FALSE]
    print(table(sample_meta$Group))
    
    if (nrow(sample_meta) < 20)
      stop(sprintf("[FATAL] %s 게이트 후 %d 샘플. 조직학 라벨을 확인하십시오.",
                   batch_name, nrow(sample_meta)))
  }
  
  sample_meta <- sample_meta %>%
    dplyr::select(Sample, Group, OS_Time, OS_Status, RFS_Time, RFS_Status, DES_Time, DES_Status, Age)
  
  common <- intersect(sample_meta$Sample, colnames(expr_log))
  message(paste("   ->", batch_name, ":", length(common), "samples loaded (", paste(unique(sample_meta$Group), collapse=","), ")"))
  
  expr_log <- canonicalize_genes(expr_log, batch_name)            # [P-19e]
  list(expr = expr_log[, common], 
       meta = sample_meta %>% filter(Sample %in% common) %>%
         mutate(Batch = batch_name,
                Cohort_ID = tolower(gsub("[^A-Za-z0-9]", "", batch_name))) %>%  # [P-14]
         column_to_rownames("Sample"))
}

# --- 3-3. CGGA Normal 로더 ---
load_cgga_normal_simple <- function(path, file_name, batch_name) {
  message(paste("\n--- (Loading)", batch_name, "데이터 처리 중 (Normal Control) ---"))
  
  f_path <- file.path(path, file_name)
  if(!file.exists(f_path)) stop(paste("File not found:", f_path))
  
  raw_data <- fread(f_path, header = TRUE)
  colnames(raw_data)[1] <- "Gene_Symbol"
  raw_data <- raw_data %>% filter(!is.na(Gene_Symbol) & Gene_Symbol != "") %>% distinct(Gene_Symbol, .keep_all = TRUE)
  
  mat <- as.matrix(raw_data[, -1, with=FALSE])
  rownames(mat) <- raw_data$Gene_Symbol
  
  # [FIX-UNIT] 구: FPKM 을 TPM 변환 없이 log2 — CGGA325/693 과 단위 불일치
  expr_log <- to_log2tpm_declared(mat, batch_name, unit = "FPKM",
                                  tpm_universe = if (exists("CGGA_TPM_UNIVERSE")) CGGA_TPM_UNIVERSE else NULL)
  
  samples <- colnames(expr_log)
  
  meta_df <- tibble(
    Sample = samples,
    Group = "Normal",
    OS_Time = as.numeric(NA),
    OS_Status = as.numeric(NA),
    RFS_Time = as.numeric(NA),    # 추가됨
    RFS_Status = as.numeric(NA),  # 추가됨
    DES_Time = as.numeric(NA),    # 추가됨
    DES_Status = as.numeric(NA),  # 추가됨
    Age = as.numeric(NA),
    Batch = batch_name
  ) %>% column_to_rownames("Sample")
  
  message(paste("   ->", batch_name, ":", length(samples), "개 Normal 샘플 로드 완료."))
  expr_log <- canonicalize_genes(expr_log, batch_name)            # [P-19e]
  meta_df$Cohort_ID <- "cgga_norm"                                # [P-14]
  list(expr = expr_log, meta = meta_df)
}

# --- 3-4. GEO 로더 ---
load_geo_data <- function(path, tpm_file_name, meta_file_name, annot_file_name, batch_name, group_logic_func) {
  message(paste("\n--- (Loading)", batch_name, "데이터 처리 중 ---"))
  
  annot_df <- fread(annot_file_name)
  annot_map <- annot_df %>% as_tibble() %>% dplyr::select(GeneID, Symbol) %>% filter(!is.na(Symbol) & Symbol != "") %>% distinct(GeneID, .keep_all=T)
  
  d_temp <- fread(file.path(path, tpm_file_name))
  colnames(d_temp)[1] <- "GeneID"
  tpm_df <- as_tibble(d_temp)
  
  tpm_symbol_df <- tpm_df %>% 
    inner_join(annot_map, by = "GeneID") %>% 
    dplyr::select(Symbol, starts_with("GSM")) %>% 
    filter(!is.na(Symbol)) %>% 
    group_by(Symbol) %>% 
    dplyr::summarise(across(where(is.numeric), mean))
  
  expr_matrix <- tpm_symbol_df %>% column_to_rownames("Symbol") %>% as.matrix()
  expr_log <- to_log2tpm_declared(expr_matrix, batch_name, unit = "TPM")   # [FIX-UNIT] NCBI 생성 TPM
  
  gse <- getGEO(filename = file.path(path, meta_file_name), GSEMatrix = TRUE)
  phenoData_df <- pData(gse) %>% rownames_to_column("Sample") %>% as_tibble()
  
  
  pData_df <- pData(getGEO(filename = file.path(path, meta_file_name)))
  os_col_name <- grep("survival|time|os", colnames(pData_df), ignore.case=T, value=T)[1]
  status_col_name <- grep("status|event|dead", colnames(pData_df), ignore.case=T, value=T)[1]
  
  meta_df_geo <- group_logic_func(phenoData_df) %>% 
    filter(Group != "Excluded") %>%
    mutate(
      Batch = batch_name,
      # [교정] os_col 및 status_col을 os_col_name 및 status_col_name으로 수정하여 검색 열을 정상 매핑합니다.
      OS_Time = if("OS_Time" %in% colnames(.)) as.numeric(.[[os_col_name]]) else as.numeric(NA),
      OS_Status = if("OS_Status" %in% colnames(.)) as.numeric(.[[status_col_name]]) else as.numeric(NA),
      RFS_Time = as.numeric(NA), 
      RFS_Status = as.numeric(NA),
      DES_Time = as.numeric(NA), 
      DES_Status = as.numeric(NA),
      Age = as.numeric(NA)
    ) %>%
    dplyr::select(Sample, Group, OS_Time, OS_Status, RFS_Time, RFS_Status, DES_Time, DES_Status, Age, Batch)
  
  common <- intersect(meta_df_geo$Sample, colnames(expr_log))
  message(paste("   ->", batch_name, ":", length(common), "개 샘플 로드 완료."))
  # [FIX-263588-AUDIT 261017i] 메타 · 발현 대응 기록 — 표본이 어디서 빠졌는지 남긴다 (구: 교집합 수만 출력)
  message(sprintf("      [%s] 메타 %d · 제외 아닌 %d (%s) · 발현 열 %d · 교집합 %d · 발현 파일에 없는 메타 %d",
                  batch_name, nrow(phenoData_df), nrow(meta_df_geo),
                  paste(names(table(meta_df_geo$Group)), as.integer(table(meta_df_geo$Group)), sep = "=", collapse = " "),
                  ncol(expr_log), length(common), length(setdiff(meta_df_geo$Sample, colnames(expr_log)))))
  
  expr_log <- canonicalize_genes(expr_log, batch_name)            # [P-19e]
  list(expr = expr_log[, common],
       meta = meta_df_geo %>% filter(Sample %in% common) %>%
         mutate(Cohort_ID = tolower(gsub("[^A-Za-z0-9]", "", batch_name))) %>%  # [P-14]
         column_to_rownames("Sample"))
}

# --- [신규] GSE121720 전용 Ensembl 및 임상 직접 파싱 로더 ---
load_gse121720_ensembl <- function(path, tpm_file_name, meta_file_name, batch_name) {
  message(paste("\n--- (Loading)", batch_name, "데이터 처리 중 (Ensembl TPM & Direct Parsing) ---"))
  
  # 1. 발현 데이터 로드
  expr_path <- file.path(path, tpm_file_name)
  if(!file.exists(expr_path)) {
    # 폴더가 다를 수 있으므로 D:/GEO_Manual_Downloads 경로도 체크
    expr_path_alt <- file.path("D:/GEO_Manual_Downloads", tpm_file_name)
    if(file.exists(expr_path_alt)) {
      expr_path <- expr_path_alt
      path <- "D:/GEO_Manual_Downloads"
    } else {
      stop(paste("File not found:", expr_path))
    }
  }
  
  d <- data.table::fread(expr_path, data.table = FALSE)
  gene_names <- as.character(d[[1]])
  expr_mat <- as.matrix(d[, -1, drop = FALSE])
  storage.mode(expr_mat) <- "double"
  
  # Ensembl -> Symbol 치환
  message("   -> 🧬 Ensembl-to-Symbol mapping...")
  if (!requireNamespace("org.Hs.eg.db", quietly = TRUE)) BiocManager::install("org.Hs.eg.db", update=FALSE, ask=FALSE)
  gene_names_clean <- gsub("\\..*$", "", gene_names)
  symbols <- suppressMessages(AnnotationDbi::mapIds(org.Hs.eg.db::org.Hs.eg.db, 
                                                    keys = gene_names_clean, 
                                                    column = "SYMBOL", 
                                                    keytype = "ENSEMBL", 
                                                    multiVals = "first"))
  valid_idx <- !is.na(symbols) & nzchar(symbols)
  expr_mat <- expr_mat[valid_idx, , drop = FALSE]
  rownames(expr_mat) <- symbols[valid_idx]
  
  # 중복 유전자 처리 (평균 발현 최대 채택)
  dup <- unique(rownames(expr_mat)[duplicated(rownames(expr_mat))])
  if (length(dup) > 0) {
    keep <- rep(TRUE, nrow(expr_mat))
    rm_all <- rowMeans(expr_mat, na.rm = TRUE)
    for (g in dup) {
      idx <- which(rownames(expr_mat) == g)
      keep[setdiff(idx, idx[which.max(rm_all[idx])])] <- FALSE
    }
    expr_mat <- expr_mat[keep, , drop = FALSE]
  }
  
  # ══════════════════════════════════════════════════════════════════════════
  # [FIX-121720-SCALE] 열합 재정규화
  #
  #  ★원자료가 TPM 규격이 아니다★
  #    전체 57,820 유전자 기준 실측 열합:
  #      Min 235,654 · Median 548,281 · Max 939,596   (TPM 이면 전부 1e6)
  #    샘플 간 4배 편차. 매핑 손실이 아니라 원본이 이미 그렇다.
  #    GEO 제출자가 TPM 으로 표기했으나 재정규화가 누락된 상태다.
  #
  #  이대로 두면 to_log2tpm 이 fpkm_or_count 로 판정하고,
  #  샘플 간 발현값 비교가 불가능해진다.
  #  .as_linear_tpm() 으로 열합을 1e6 에 맞춘 뒤 log2 변환한다.
  #
  #  ★Ensembl→Symbol 매핑 이후에 적용해야 한다★
  #    매핑에서 유전자가 빠진 뒤 재정규화해야 남은 유전자 기준 1e6 이 된다.
  # ══════════════════════════════════════════════════════════════════════════
  .cs_before <- summary(colSums(expr_mat, na.rm = TRUE))
  message(sprintf("   [FIX-121720-SCALE] 재정규화 전 열합: Min %.3e / Median %.3e / Max %.3e",
                  .cs_before[["Min."]], .cs_before[["Median"]], .cs_before[["Max."]]))
  
  expr_mat <- .as_linear_tpm(expr_mat)
  
  # 스케일 변환 및 정규화
  expr_log <- to_log2tpm(expr_mat, batch_name)
  expr_log <- canonicalize_genes(expr_log, batch_name)
  
  # 2. 메타데이터 로드
  meta_path <- file.path(path, meta_file_name)
  gse_obj <- GEOquery::getGEO(filename = meta_path, GSEMatrix = TRUE, getGPL = FALSE)
  pdata_df <- as.data.frame(Biobase::pData(gse_obj))
  
  pdata_df$Sample_GSM <- rownames(pdata_df)
  pdata_df$Sample <- trimws(gsub("\\s*\\[.*\\].*", "", pdata_df$title))
  
  extract_char <- function(df, key_pattern) {
    char_cols <- grep("^characteristics_ch1", colnames(df), value = TRUE)
    result <- rep(NA, nrow(df))
    for(col in char_cols) {
      vals <- as.character(df[[col]])
      matches <- grepl(key_pattern, vals, ignore.case = TRUE)
      if(any(matches)) {
        parts <- strsplit(vals[matches], ":")
        extracted_vals <- sapply(parts, function(p) {
          if(length(p) >= 2) trimws(paste(p[-1], collapse = ":")) else NA
        })
        result[matches] <- extracted_vals
      }
    }
    return(result)
  }
  
  os_months <- extract_char(pdata_df, "os \\(overall survival, month\\)")
  status_val <- extract_char(pdata_df, "survival_status")
  age_val <- extract_char(pdata_df, "age")
  
  pdata_df$OS_Time <- as.numeric(os_months) * 30.4
  pdata_df$OS_Status <- ifelse(grepl("dead|deceased|1", status_val, ignore.case = TRUE), 1, 0)
  pdata_df$Age <- as.numeric(age_val)
  # [FIX-121720-KV 261017h] 'key: value' 특성을 key 로 읽는 헬퍼 — key 가 key_regex 와 맞는 첫 특성의 value (아래 PFS · IDH 판정이 쓴다)
  #   extract_char() 는 '값 전체'에 패턴을 걸고 맞는 열을 차례로 덮어써서, 여러 열에 걸리는 패턴('idh')은 마지막 열만 남는다.
  .kv121720 <- function(df, key_regex) {
    out <- rep(NA_character_, nrow(df))
    for (col in grep("^characteristics_ch1", colnames(df), value = TRUE)) {
      v <- as.character(df[[col]])
      k <- tolower(trimws(sub(":.*$", "", v)))
      hit <- is.na(out) & !is.na(v) & grepl(":", v, fixed = TRUE) & grepl(key_regex, k)
      out[hit] <- trimws(sub("^[^:]*:", "", v[hit]))
    }
    out
  }
  # [FIX-121720-PFS 261017h] GEO 특성의 무진행생존 ('progression: 0/1' · 'pfs (progression-free survival, month): n') → 아래 combined_meta 의 RFS 칸
  #   구: RFS 칸을 NA 로 고정 → Script 8 Module 2 'Skipping EXTERNAL : Insufficient data for Recurrence_Free_Survival'
  .pfs_m <- suppressWarnings(as.numeric(.kv121720(pdata_df, "^pfs")))
  .prog  <- suppressWarnings(as.numeric(.kv121720(pdata_df, "^progression$")))
  pdata_df$PFS_Time_121720   <- .pfs_m * 30.4   # 개월 → 일 (OS 와 같은 환산)
  pdata_df$PFS_Status_121720 <- .prog            # 1 = 진행
  message(sprintf("   [FIX-121720-PFS] PFS 있음 %d / %d · 진행 사건 %d (RFS 칸에 넣음 — 논문에는 PFS 로 표기)",
                  sum(!is.na(.pfs_m) & !is.na(.prog)), nrow(pdata_df), sum(.prog %in% 1)))
  # ══════════════════════════════════════════════════════════════════════════
  # [FIX-121720-GRP] 뇌 부위 참조 프로파일 및 IDH-mutant 배제
  #
  #  ★배제 1 — 뇌 부위 참조★
  #    frontal · occipital · parietal · temporal · total_brain 다섯 컬럼은
  #    개별 검체가 아니라 부위별 참조 프로파일 / 집계값이다.
  #    열합이 45만~56만으로 환자 샘플 범위 안에 있어 자동으로 걸러지지 않는다.
  #    집계값을 정상 대조군에 넣으면 분산 구조가 개별 검체와 달라
  #    배치효과와 생물학적 차이가 구분되지 않는다.
  #
  #  ★배제 2 — IDH-mutant★
  #    통합형 기록: GSE121720 에 IDH-mutant 12건. WHO 2021 기준 별개 질환.
  #
  #  ★순서 주의★ 참조 프로파일을 맨 앞에서 먼저 차단해야 한다.
  #    "frontal" 등이 아래 Normal 정규식에도 걸리기 때문이다.
  # ══════════════════════════════════════════════════════════════════════════
  # [FIX-121720-GRP v2] 부위 검체와 파생 집계값을 분리한다
  #   .BRAIN_LOBE : 실제 사후 정상 뇌 검체 4건 → Normal 로 편입
  #   .BRAIN_AGG  : total_brain 은 4개 엽 평균과 r = 0.9942 인 파생값 → 계속 배제
  .BRAIN_LOBE <- c("frontal", "occipital", "parietal", "temporal")
  .BRAIN_AGG  <- c("total_brain", "total brain", "nbr_average", "nbr average")
  .BRAIN_REF  <- c(.BRAIN_LOBE, .BRAIN_AGG)   # 하위 호환용
  
  # [FIX-121720-IDH 261017h] IDH-mutant 판정을 특성의 key 로 한다
  #   구: .idh_txt <- extract_char(pdata_df, "idh") — 'idh' 가 걸리는 열(subtype: IDH · idh1 · idh2)을 차례로 덮어써서 마지막 열
  #       ('idh2 mutation status: wt')만 남았고, key 를 뗀 값('wt')에 "IDH.?mut|mutant|R132|R140" 을 걸어 IDH 아형 12개를 모두 놓쳤다
  #       (개량6 로그: '[FIX-121720-GRP] 배제 0 (집계값 0 · IDH-mut 0) · Normal 4 · Primary 60').
  #   근거: GEO 설계 '60 adult GBs (IDH 12 · MES 18 · RTK I 12 · RTK II 18)' · Wu 2020 Nat Commun 'All IDH samples had IDH1 R132H mutations and G-CIMP'
  #   [261017i] 진단(실제 series_matrix): 표본 특성은 IDH 12 · MES 19 · RTK_I 12 · RTK_II 17 (= 논문) · subtype IDH 12 = idh1 R132H 12 (불일치 0) · idh2 전부 wt
  #     배제 12: AK015 AK041 AK066 AK068 AK076 AK085 AK102 AK103 AK124 AK199 AK213 AK231 · PFS 58 (사건 41) → IDH-wt 46 (사건 38)
  .sub121720  <- .kv121720(pdata_df, "^subtype$")
  .idh1121720 <- .kv121720(pdata_df, "^idh1")
  .idh2121720 <- .kv121720(pdata_df, "^idh2")
  .is_mut121720 <- function(x) grepl("mut|R132|R172|R140|positive|^yes$", x, ignore.case = TRUE) &
                               !grepl("^wt$|wild|^neg|^no$|^none$", x, ignore.case = TRUE)
  .idh_sub121720 <- grepl("^IDH", .sub121720, ignore.case = TRUE) & !grepl("wt|wild", .sub121720, ignore.case = TRUE)
  .idh_var121720 <- .is_mut121720(.idh1121720) | .is_mut121720(.idh2121720)
  .idh_mut121720 <- .idh_sub121720 | .idh_var121720   # 아형 IDH 또는 IDH1/2 변이 — 하나라도 해당하면 배제
  .tab121720 <- table(.sub121720)
  message(sprintf("   [FIX-121720-IDH] 아형 %s | 아형 IDH %d · IDH1/2 변이 %d · 둘 불일치 %d → IDH-mutant 배제 %d",
                  if (length(.tab121720)) paste(names(.tab121720), as.integer(.tab121720), collapse = " · ") else "(subtype 항목 없음)",
                  sum(.idh_sub121720), sum(.idh_var121720), sum(xor(.idh_sub121720, .idh_var121720)), sum(.idh_mut121720)))
  if (!any(.idh_mut121720))
    warning("[FIX-121720-IDH] IDH-mutant 0개 — GEO 설계상 IDH 아형 12개. series_matrix 의 characteristics key 이름을 확인하십시오")

  #  ★순서 주의★ 파생 집계값 → IDH-mutant → 부위 검체(Normal) → 나머지(Primary)
  pdata_df$Group <- dplyr::case_when(
    tolower(trimws(pdata_df$Sample)) %in% .BRAIN_AGG                    ~ "Excluded",
    grepl("total.?brain", pdata_df$Sample, ignore.case = TRUE)          ~ "Excluded",
    .idh_mut121720                                                       ~ "Excluded",   # [FIX-121720-IDH]
    tolower(trimws(pdata_df$Sample)) %in% .BRAIN_LOBE                   ~ "Normal",
    grepl("normal|cortex|non-?tumor", pdata_df$Sample, ignore.case = TRUE) ~ "Normal",
    TRUE ~ "Primary"
  )

  message(sprintf("   [FIX-121720-GRP] 배제 %d (집계값 %d · IDH-mut %d) · Normal %d · Primary %d",
                  sum(pdata_df$Group == "Excluded"),
                  sum(tolower(trimws(pdata_df$Sample)) %in% .BRAIN_AGG |
                        grepl("total.?brain", pdata_df$Sample, ignore.case = TRUE)),
                  sum(.idh_mut121720),
                  sum(pdata_df$Group == "Normal"),
                  sum(pdata_df$Group == "Primary")))
  
  
  # ID 매핑
  common_gsm <- intersect(pdata_df$Sample_GSM, colnames(expr_log))
  if (length(common_gsm) > 0) {
    pdata_df$Final_Sample <- pdata_df$Sample_GSM
  } else {
    mapping_vector <- sapply(colnames(expr_log), function(expr_id) {
      matches <- apply(pdata_df, 1, function(row) any(grepl(expr_id, as.character(row), ignore.case = TRUE)))
      if (any(matches)) pdata_df$Sample[which(matches)[1]] else NA
    })
    valid_mappings <- mapping_vector[!is.na(mapping_vector)]
    if (length(valid_mappings) > 0) {
      expr_log <- expr_log[, names(valid_mappings), drop = FALSE]
      colnames(expr_log) <- valid_mappings
      pdata_df$Final_Sample <- pdata_df$Sample
    }
  }
  
  combined_meta <- pdata_df %>%
    filter(!is.na(Final_Sample)) %>%
    filter(Group != "Excluded") %>%          # [FIX-121720-GRP]
    mutate(Sample = Final_Sample, Batch = batch_name,
           RFS_Time = PFS_Time_121720, RFS_Status = PFS_Status_121720,   # [FIX-121720-PFS 261017h] 구: NA 고정
           DES_Time = NA_real_, DES_Status = NA_real_) %>%
    dplyr::select(Sample, Group, OS_Time, OS_Status, RFS_Time, RFS_Status, DES_Time, DES_Status, Age, Batch)
  
  rownames(combined_meta) <- make.unique(as.character(combined_meta$Sample))
  common <- intersect(combined_meta$Sample, colnames(expr_log))
  message(paste("   ->", batch_name, ":", length(common), "samples loaded."))
  
  list(expr = expr_log[, common, drop = FALSE], 
       meta = combined_meta[common, , drop = FALSE] %>% mutate(Cohort_ID = "geo121720"))
}

# --- [Part 1-C] GSE301596 전용 강제 매칭 로더 (Force Order Match) ---
load_gse301596_symbol <- function(path, tpm_file_name, meta_file_name, batch_name, group_logic_func) {
  message(paste("\n--- (Loading)", batch_name, "데이터 처리 중 (Force Matching) ---"))
  
  # 1. TPM 데이터 로드
  tpm_path <- file.path(path, tpm_file_name)
  if(!file.exists(tpm_path)) stop(paste("File not found:", tpm_path))
  
  raw_df <- fread(tpm_path, header=TRUE)
  gene_col <- colnames(raw_df)[1] 
  message(paste("   -> Gene Column:", gene_col))
  
  # 중복 유전자 처리
  expr_df <- raw_df %>%
    group_by(across(all_of(gene_col))) %>%
    dplyr::summarise(across(where(is.numeric), mean)) %>%
    ungroup()
  
  # 매트릭스 변환
  expr_mat <- expr_df %>% column_to_rownames(gene_col) %>% as.matrix()
  
  # [FIX-UNIT] 구: max > 50 일 때만 log2 (조건부·감사 기록 없음) → 선언형 변환
  expr_mat <- to_log2tpm_declared(expr_mat, batch_name, unit = "TPM")
  
  # 2. 메타데이터 로드
  gse <- getGEO(filename = file.path(path, meta_file_name), GSEMatrix = TRUE)
  meta_df <- pData(gse) %>% rownames_to_column("Sample") %>% as_tibble()
  
  # 3. 강제 매칭 로직 (ID 기반 안전 매칭으로 변경)
  n_expr <- ncol(expr_mat)
  n_meta <- nrow(meta_df)
  
  message(paste("   -> Expr Columns:", n_expr, "/ Meta Rows:", n_meta))
  
  #  [수정됨] 정확한 ID 교집합 추출
  common_ids <- intersect(colnames(expr_mat), meta_df$Sample)
  
  # 이름 형식이 미세하게 다를 경우(예: 점과 하이픈 차이) 정제 후 재시도
  if(length(common_ids) == 0) {
    colnames(expr_mat) <- str_replace_all(colnames(expr_mat), "[_-]", ".")
    meta_df$Sample <- str_replace_all(meta_df$Sample, "[_-]", ".")
    common_ids <- intersect(colnames(expr_mat), meta_df$Sample)
  }
  
  # ══════════════════════════════════════════════════════════════════════════
  # [FIX-301596] description 컬럼의 Library name 으로 매칭
  #
  #  이 시리즈는 발현 파일 컬럼이 GSM 이 아니라 내부 라이브러리 ID(sampleNNN)다.
  #  GEO 메타의 description 에 "Library name: sampleNNN" 형태로 들어 있다.
  #    발현 컬럼    : sample17, sample925, ...
  #    GEO rownames : GSM9086036, GSM9086037, ...
  #    description  : "Library name: sample17"
  #
  #  ★순서 매칭은 절대 하지 않는다★ 개수가 같아도 순서가 같다는 보장이 없다.
  # ══════════════════════════════════════════════════════════════════════════
  if(length(common_ids) == 0 && "description" %in% colnames(meta_df)) {
    lib_id <- str_trim(str_replace(as.character(meta_df$description),
                                   regex("^\\s*Library\\s*name\\s*:\\s*", ignore_case = TRUE), ""))
    n_hit <- sum(lib_id %in% colnames(expr_mat))
    message(sprintf("   -> [FIX-301596] Library name 매칭 시도: %d / %d", n_hit, nrow(meta_df)))
    
    if(n_hit >= 0.8 * nrow(meta_df)) {
      # 발현 컬럼을 GSM 으로 개명한다 (역방향이 아니라 이 방향이어야
      # 하류의 meta_df$Sample = GSM 규약과 일치한다)
      map_lib2gsm <- setNames(meta_df$Sample, lib_id)
      new_cn <- map_lib2gsm[colnames(expr_mat)]
      keep   <- !is.na(new_cn)
      
      if(sum(keep) < ncol(expr_mat))
        message(sprintf("   -> [FIX-301596] 메타에 없는 발현 컬럼 %d개 제거", sum(!keep)))
      
      expr_mat <- expr_mat[, keep, drop = FALSE]
      colnames(expr_mat) <- as.character(new_cn[keep])
      common_ids <- intersect(colnames(expr_mat), meta_df$Sample)
      message(sprintf("   -> [FIX-301596] 매칭 성공: %d 샘플", length(common_ids)))
    } else {
      message("   -> [FIX-301596] 매칭률 80%% 미만. 라벨 셔플 위험으로 중단합니다.")
    }
  }
  
  if(length(common_ids) > 0) {
    expr_mat <- expr_mat[, common_ids, drop=FALSE]
    meta_df <- meta_df %>% filter(Sample %in% common_ids)
    message(paste("   -> [성공]", length(common_ids), "개 샘플 ID 기반 매칭 완료."))
  } else {
    # 무작정 자르지 않고, title(설명) 기반으로 이차 매칭 시도
    .norm <- function(x) gsub("[^a-z0-9]", "", tolower(as.character(x)))
    idx <- match(.norm(colnames(expr_mat)), .norm(meta_df$title))
    if(sum(!is.na(idx)) >= 0.9 * ncol(expr_mat)) {
      keep <- !is.na(idx)
      expr_mat <- expr_mat[, keep, drop = FALSE]
      colnames(expr_mat) <- meta_df$Sample[idx[keep]]
      message("   -> [성공] title 기반 2차 매칭 완료.")
    } else {
      stop(sprintf("[%s] 라벨 셔플 방지: 샘플 ID가 전혀 매치되지 않습니다. 강제 병합을 중단합니다.", batch_name))
    }
  }
  
  # 4. 그룹 정의 및 최종 필터링
  meta_final <- group_logic_func(meta_df) %>% 
    filter(Group != "Excluded") %>%
    mutate(Batch = batch_name, OS_Time=NA, OS_Status=NA, Age=NA) %>%
    dplyr::select(Sample, Group, OS_Time, OS_Status, Age, Batch,
                  any_of(c("Tissue", "PatientID", "Patient_Block", "Assign", "Observe_Independent"))) %>%   # [PLAN-UNI]
    column_to_rownames("Sample")
  
  common <- intersect(colnames(expr_mat), rownames(meta_final))
  message(paste("   ->", batch_name, ":", length(common), "개 샘플 최종 로드."))
  
  expr_mat <- canonicalize_genes(expr_mat, batch_name)            # [P-19e]
  meta_final$Cohort_ID <- tolower(gsub("[^A-Za-z0-9]", "", batch_name))  # [P-14]
  return(list(expr = expr_mat[, common], meta = meta_final[common, ]))
}


### ======================================================================================= ###
### [Part 1-D] 실제 데이터 로드 실행 (Ultimate Lineup v26.1) - 그룹핑 함수 포함             ###
### ======================================================================================= ###

# --- 그룹핑 함수들 (Recurrence 감지 로직 추가) ---
get_groups_gse119834 <- function(d) {
  d %>% dplyr::select(Sample, title) %>% 
    mutate(Group = case_when(
      # NSC 또는 neural stem 단어가 들어가면 정상 대조군(Normal)으로 분류합니다.
      # [FIX-119834-GRP] NSC 9건은 배양 신경줄기세포다. 조직 Normal 과 섞을 수 없다.
      #   이 코호트 구성: 조직 GBM 45 · 배양 GSC 44 · 배양 NSC 9 (실측)
      str_detect(title, regex("NSC|neural stem", ignore_case = TRUE)) ~ "Excluded",
      str_detect(title, regex("Normal", ignore_case = TRUE)) ~ "Normal",
      str_detect(title, regex("recurr|relapse", ignore_case = TRUE)) ~ "Recurrence",
      str_detect(title, regex("GBM|Glioblastoma|tumor", ignore_case = TRUE)) ~ "Primary",
      TRUE ~ "Excluded"
    )) %>% dplyr::select(Sample, Group)
}

get_groups_gse301596 <- function(d) {
  # ══════════════════════════════════════════════════════════════════════════
  # [PLAN-UNI] 통합형 G2 · R2 · R3 이식 — 조직 4군 판정 + 환자 블록 배정
  #   GEO 설계: 140 GBM / 42 Tumor-free SVZ(GBM환자) / 21 Cortex(GBM환자) / 8 control SVZ(비GBM)
  #   Normal 정의 = Std (Control_SVZ 8 + Cortex 21 = 29) — 통합형 R6 DIAG_NORMAL 6검정 확정
  #   TumorFree_SVZ 는 전암(7 gain/10 loss) → Observe_SVZ (Normal 아님)
  #   ★환자 누수 차단★ Normal 을 제공한 환자의 모든 샘플은 학습 블록으로 함께 보낸다.
  #     나머지 GBM 전용 환자의 Primary 만 외부검증(EXT)으로 간다.
  # ══════════════════════════════════════════════════════════════════════════
  .def <- c("Control_SVZ", "Cortex")
  out <- d %>% dplyr::select(Sample, title) %>%
    mutate(
      # ★순서 중요★ "Tumor-free SVZ" 가 GBM 규칙의 tumor 에도 걸리므로 선순위
      Tissue = case_when(
        str_detect(title, regex("control\\s*SVZ", ignore_case = TRUE))          ~ "Control_SVZ",
        str_detect(title, regex("tumou?r-?\\s*free|subventricular",
                                ignore_case = TRUE))                            ~ "TumorFree_SVZ",
        str_detect(title, regex("cortex", ignore_case = TRUE))                  ~ "Cortex",
        str_detect(title, regex("\\bGBM\\b|glioblastoma", ignore_case = TRUE))  ~ "GBM",
        TRUE ~ "Other"),
      PatientID = str_replace_all(str_extract(title, "(?i)Patient\\s*\\d+"), "\\s+", "_"),
      Group = case_when(Tissue == "GBM"           ~ "Primary",
                        Tissue %in% .def          ~ "Normal",
                        Tissue == "TumorFree_SVZ" ~ "Observe_SVZ",
                        TRUE                      ~ "Excluded"))
  .pid <- out$PatientID
  .pid[is.na(.pid)] <- paste0("UNK_", seq_len(sum(is.na(.pid))))
  .norm_pt <- unique(.pid[out$Group == "Normal"])
  out$Patient_Block <- ifelse(.pid %in% .norm_pt, "TRAIN_BLOCK", "EXTVAL_BLOCK")
  out$Assign <- dplyr::case_when(
    out$Group == "Normal"                                       ~ "TRAIN",
    out$Group == "Primary" & out$Patient_Block == "TRAIN_BLOCK" ~ "TRAIN",
    out$Group == "Primary"                                      ~ "EXTVAL",
    out$Group == "Observe_SVZ"                                  ~ "OBSERVE",
    TRUE                                                        ~ "EXCLUDED")
  out$Observe_Independent <- out$Group == "Observe_SVZ" & out$Patient_Block == "EXTVAL_BLOCK"
  # 다른 코호트 ID 와 충돌하지 않도록 접두어를 붙인다 (groupKFold 환자 단위 분할용)
  out$PatientID <- paste0("GSE301596_", .pid)
  message(sprintf("   [G2] 조직 분포: %s",
                  paste(names(table(out$Tissue)), as.integer(table(out$Tissue)), sep = "=", collapse = " · ")))
  message(sprintf("   [R2] 환자 블록: Normal제공 %d명 / 전체 %d명 | 배정 %s",
                  length(.norm_pt), length(unique(.pid)),
                  paste(names(table(out$Assign)), as.integer(table(out$Assign)), sep = "=", collapse = " · ")))
  out %>% dplyr::select(Sample, Group, Tissue, PatientID, Patient_Block, Assign, Observe_Independent)
}


# ══════════════════════════════════════════════════════════════════════════
# [EXP-DB] GSE139533 (Mainz — Kim EL et al., Cancers 2020;12(2):520) — 통합형 P9-2 이식
#  총 155 = 조직 127 + GSC 배양 28(_ZK 접미사, 배제)
#  조직 127 = 원발 74 + 재발 41 + 2차재발 12
#  ★다구역 샘플링★ 제목 = <환자>_<종양>_<구역>. 외부검증은 TumorID 단위 집계가 주분석.
#  ★Normal 없음★ N-P 에는 기여하지 않는다 (P-R 외부검증 D2)
#  [EXP-DB 추가] 2차 재발 12 배제 — 통합형 주석은 "배제" 였으나 코드의 recurren 규칙이
#                2차 재발까지 Recurrence 로 잡았다. 1차 재발만 P→R 대비에 맞는다.
# ══════════════════════════════════════════════════════════════════════════
get_groups_gse139533 <- function(d) {
  ch   <- grep("^characteristics_ch1", colnames(d), value = TRUE)
  blob <- if (length(ch)) apply(d[, ch, drop = FALSE], 1,
                                function(r) paste(as.character(r), collapse = " ; ")) else rep("", nrow(d))
  ttl  <- as.character(d$title)
  out <- tibble::tibble(Sample = d$Sample, title = ttl, blob = blob) %>%
    dplyr::mutate(
      Tissue = dplyr::case_when(
        stringr::str_detect(title, stringr::regex("_ZK($|_)", ignore_case = TRUE)) ~ "GSC_culture",
        stringr::str_detect(blob, stringr::regex("stem cell|culture|cell line", TRUE)) ~ "GSC_culture",
        TRUE ~ "Tumor_tissue"),
      .prs = dplyr::case_when(
        stringr::str_detect(blob, stringr::regex("second(ary)?\\s*recurren|2nd\\s*recurren|re-?recurren", TRUE)) ~ "SecondRecurrence",
        stringr::str_detect(blob, stringr::regex("recurren|relapse|rezidiv", TRUE)) ~ "Recurrence",
        stringr::str_detect(blob, stringr::regex("primary|newly\\s*diagnos|initial", TRUE)) ~ "Primary",
        TRUE ~ NA_character_),
      Group = dplyr::case_when(Tissue == "GSC_culture"      ~ "Excluded",
                               .prs == "SecondRecurrence"  ~ "Excluded",
                               .prs == "Recurrence"        ~ "Recurrence",
                               .prs == "Primary"           ~ "Primary",
                               TRUE                        ~ "Excluded"),
      .pat = stringr::str_match(title, "^([0-9]+)_")[, 2],
      .tum = stringr::str_match(title, "^[0-9]*_([0-9]+)_")[, 2],
      TumorID   = ifelse(is.na(.tum), paste0("UNK_", Sample), paste0("GSE139533_T", .tum)),
      PatientID = ifelse(is.na(.pat), paste0("GSE139533_NOPID_", TumorID), paste0("GSE139533_P", .pat)))
  nu <- sum(out$Tissue == "Tumor_tissue" & is.na(out$.prs))
  if (nu > 0) message(sprintf("   ⚠️ [MZ] 조직인데 P/R 판정 실패 %d개 → Excluded. characteristics 원문:\n      %s",
                              nu, paste(utils::head(unique(out$blob[out$Tissue == "Tumor_tissue" & is.na(out$.prs)]), 2),
                                        collapse = "\n      ")))
  message(sprintf("   [MZ] 조직 %d / 배양 %d / 2차재발 배제 %d | %s",
                  sum(out$Tissue == "Tumor_tissue"), sum(out$Tissue == "GSC_culture"),
                  sum(out$.prs %in% "SecondRecurrence" & out$Tissue == "Tumor_tissue"),
                  paste(names(table(out$Group)), as.integer(table(out$Group)), sep = "=", collapse = " · ")))
  out %>% dplyr::select(Sample, Group, Tissue, PatientID, TumorID)
}

load_gse139533_counts <- function(path, count_file, meta_file, batch_name, group_logic_func) {
  message(paste("\n--- (Loading)", batch_name, "(protein_coding counts) ---"))
  d <- data.table::fread(file.path(path, count_file), data.table = FALSE)
  m <- as.matrix(d[, -1, drop = FALSE]); storage.mode(m) <- "double"
  rownames(m) <- as.character(d[[1]])
  m    <- .count_to_linear_tpm_symbol(m, batch_name)          # ★counts → 정식 TPM★
  expr <- to_log2tpm_declared(m, batch_name, unit = "TPM")     # [FIX-UNIT] 감사 기록
  expr <- canonicalize_genes(expr, batch_name)

  gse  <- getGEO(filename = file.path(path, meta_file), GSEMatrix = TRUE)
  meta <- pData(gse) %>% rownames_to_column("Sample") %>% as_tibble()

  ## 발현 컬럼명은 GSM 이 아니라 title 이다. ★위치 대입 금지★
  .norm <- function(x) gsub("[^a-z0-9]", "", tolower(as.character(x)))
  cid <- intersect(colnames(expr), meta$Sample)
  if (length(cid) < 0.9 * ncol(expr)) {
    kt <- .norm(meta$title); ke <- .norm(colnames(expr))
    if (anyDuplicated(kt[kt != ""]) || anyDuplicated(ke[ke != ""]))
      stop(sprintf("[%s] title 정규화 후 키 충돌 — 라벨 셔플 위험", batch_name))
    idx <- match(ke, kt)
    message(sprintf("   [MZ] title 매칭 %d/%d", sum(!is.na(idx)), ncol(expr)))
    if (sum(!is.na(idx)) < 0.9 * ncol(expr))
      stop(sprintf("[%s] 샘플 매칭 실패. 발현 컬럼 예: %s / title 예: %s", batch_name,
                   paste(utils::head(colnames(expr), 3), collapse = " | "),
                   paste(utils::head(meta$title, 3), collapse = " | ")))
    k <- !is.na(idx); expr <- expr[, k, drop = FALSE]; colnames(expr) <- meta$Sample[idx[k]]
  } else expr <- expr[, cid, drop = FALSE]
  meta <- meta %>% filter(Sample %in% colnames(expr))

  mf <- group_logic_func(meta) %>% filter(Group != "Excluded") %>%
    mutate(Batch = batch_name, OS_Time = NA_real_, OS_Status = NA_real_, Age = NA_real_) %>%
    dplyr::select(Sample, Group, OS_Time, OS_Status, Age, Batch, Tissue, PatientID, TumorID) %>%
    column_to_rownames("Sample")
  mf$Cohort_ID <- tolower(gsub("[^A-Za-z0-9]", "", batch_name))
  cm <- intersect(colnames(expr), rownames(mf))
  message(sprintf("   -> %s : %d samples / %d tumors / %d patients", batch_name, length(cm),
                  length(unique(mf[cm, "TumorID"])), length(unique(mf[cm, "PatientID"]))))
  message("   ⚠️ [MZ] 생존 미제공 → Cox 기여 0. 다구역이므로 TumorID 단위 집계 필요")
  list(expr = expr[, cm, drop = FALSE], meta = mf[cm, , drop = FALSE])
}

# ══════════════════════════════════════════════════════════════════════════
# [EXP-DB] GSE155434 (UCSF) — featureCounts 엑손 RAW.tar — 통합형 P9-3 이식
#  유전자 길이는 자기 파일의 엑손 좌표(union)에서 뽑는다. IDH-MT 배제.
#  ★플랫폼 확인★ 보충파일 경로에 RNA_Exome 이 있으면 캡처 기반 — 논문에 공시
# ══════════════════════════════════════════════════════════════════════════
get_groups_gse155434 <- function(d) {
  ch <- grep("^characteristics_ch1|^source_name_ch1", colnames(d), value = TRUE)
  blob <- apply(d[, c("title", ch), drop = FALSE], 1,
                function(r) paste(as.character(r), collapse = " ; "))
  out <- tibble::tibble(Sample = d$Sample, blob = blob) %>%
    dplyr::mutate(
      ## [FIX-UC1] ★필드 값을 파싱한다★ 자유 텍스트 검색은 필드 "이름"에 걸린다.
      .pr  = stringr::str_match(blob,
                                stringr::regex("primary\\s*/\\s*recurrent\\s*:\\s*([A-Za-z]+)", TRUE))[, 2],
      .idh = stringr::str_match(blob,
                                stringr::regex("idh[ _]*mutation\\s*:\\s*([A-Za-z]+)", TRUE))[, 2],
      Group = dplyr::case_when(
        is.na(.pr)                                    ~ "Excluded",
        grepl("^recur",  .pr, ignore.case = TRUE)      ~ "Recurrence",
        grepl("^prim",   .pr, ignore.case = TRUE)      ~ "Primary",
        grepl("^normal", .pr, ignore.case = TRUE)      ~ "Normal",
        TRUE                                           ~ "Excluded"),
      IDH = dplyr::case_when(
        is.na(.idh)                                   ~ "Unknown",
        grepl("^(mut|mt)", .idh, ignore.case = TRUE)  ~ "MT",
        grepl("^wt|wild",  .idh, ignore.case = TRUE)  ~ "WT",
        TRUE                                           ~ "Unknown"),
      Tissue = "Tumor_tissue",
      .p1 = stringr::str_match(blob,
                               stringr::regex("patient\\s*id\\s*:\\s*([0-9A-Za-z]+)", TRUE))[, 2],
      .p2 = stringr::str_match(blob, "\\b(SF[0-9]{3,6})\\b")[, 2],
      PatientID = dplyr::coalesce(.p1, .p2))
  ## ★IDH-mutant 배제★ WHO 2021 — 파이프라인 전체 방침(확정 MT 만 배제)과 일치
  out$Group[out$IDH == "MT"] <- "Excluded"
  message(sprintf("   [UC] %s | IDH-MT 배제 %d | 환자ID 추출 %d/%d",
                  paste(names(table(out$Group)), as.integer(table(out$Group)), sep = "=", collapse = " · "),
                  sum(out$IDH == "MT"), sum(!is.na(out$PatientID)), nrow(out)))
  if (all(out$Group == "Excluded"))
    message("   ❌ [UC] 전량 Excluded — characteristics 원문:\n      ",
            paste(utils::head(unique(out$blob), 3), collapse = "\n      "))
  out$PatientID <- ifelse(is.na(out$PatientID), paste0("GSE155434_NOPID_", out$Sample),
                          paste0("GSE155434_", out$PatientID))
  out %>% dplyr::select(Sample, Group, Tissue, PatientID, IDH)
}

.union_exon_length_from_fc <- function(f) {
  d <- data.table::fread(f, skip = "Geneid",
                         select = c("Geneid", "Chr", "Start", "End"), data.table = TRUE)
  d <- unique(d)
  d[, gid := .GRP, by = .(Geneid, Chr)]
  data.table::setorder(d, gid, Start, End)
  d[, cm  := data.table::shift(cummax(End), fill = 0L), by = gid]
  d[, run := cumsum(Start > cm), by = gid]
  seg <- d[, .(s = min(Start), e = max(End)), by = .(Geneid, gid, run)]
  len <- seg[, .(L = sum(e - s + 1)), by = Geneid]
  out <- setNames(as.numeric(len$L), sub("\\..*$", "", len$Geneid))
  out[!duplicated(names(out))]
}

load_gse155434_exon <- function(path, meta_file, batch_name, group_logic_func,
                                exdir = file.path(path, "exon"),
                                tar_file = file.path(path, "GSE155434_RAW.tar")) {
  message(paste("\n--- (Loading)", batch_name, "(featureCounts exon) ---"))
  if (!dir.exists(exdir) || !length(list.files(exdir, pattern = "feature_count"))) {
    if (!file.exists(tar_file)) stop(sprintf("[%s] RAW.tar 없음: %s", batch_name, tar_file))
    dir.create(exdir, showWarnings = FALSE, recursive = TRUE)
    message("   [UC] TAR 해제..."); untar(tar_file, exdir = exdir)
  }
  fl <- list.files(exdir, pattern = "feature_count.*\\.gz$", full.names = TRUE)
  if (!length(fl)) stop(sprintf("[%s] 엑손 파일 0개: %s", batch_name, exdir))
  message(sprintf("   [UC] 엑손 파일 %d개", length(fl)))

  gene_len <- .union_exon_length_from_fc(fl[1])
  message(sprintf("   [UC] union-exon 길이 %d 유전자 (중앙 %.0f bp)",
                  length(gene_len), stats::median(gene_len)))

  read1 <- function(f) {
    d <- data.table::fread(f, skip = "Geneid", data.table = TRUE)
    data.table::setnames(d, ncol(d), "cnt")
    g <- d[, .(cnt = sum(cnt, na.rm = TRUE)), by = Geneid]
    setNames(g$cnt, sub("\\..*$", "", g$Geneid))
  }
  lst  <- lapply(fl, read1)
  names(lst) <- sub("^(GSM[0-9]+)_.*$", "\\1", basename(fl))
  gcom <- Reduce(intersect, lapply(lst, names))
  cnt  <- vapply(lst, function(v) v[gcom], numeric(length(gcom))); rownames(cnt) <- gcom

  g <- intersect(rownames(cnt), names(gene_len))
  message(sprintf("   [UC] 길이 매칭 %d/%d", length(g), nrow(cnt)))
  m <- .as_linear_tpm(cnt[g, , drop = FALSE] / (gene_len[g] / 1000))

  ## ENSG → 심볼 (org.Hs.eg.db)
  if (!requireNamespace("org.Hs.eg.db", quietly = TRUE)) stop("[UC] org.Hs.eg.db 필요")
  sy <- AnnotationDbi::mapIds(org.Hs.eg.db::org.Hs.eg.db, rownames(m), "SYMBOL", "ENSEMBL")
  ok <- !is.na(sy)
  message(sprintf("   [UC] ENSG→심볼 %d/%d", sum(ok), nrow(m)))
  m <- m[ok, , drop = FALSE]; rownames(m) <- unname(sy[ok])
  m <- .as_linear_tpm(m)

  expr <- to_log2tpm_declared(m, batch_name, unit = "TPM")     # [FIX-UNIT] 감사 기록
  expr <- canonicalize_genes(expr, batch_name)

  gse  <- getGEO(filename = file.path(path, meta_file), GSEMatrix = TRUE)
  meta <- pData(gse) %>% rownames_to_column("Sample") %>% as_tibble()
  cid  <- intersect(colnames(expr), meta$Sample)
  if (!length(cid)) stop(sprintf("[%s] GSM 매칭 0 — 파일명 규칙 확인", batch_name))
  expr <- expr[, cid, drop = FALSE]; meta <- meta %>% filter(Sample %in% cid)

  mf <- group_logic_func(meta) %>% filter(Group != "Excluded") %>%
    mutate(Batch = batch_name, OS_Time = NA_real_, OS_Status = NA_real_, Age = NA_real_) %>%
    dplyr::select(Sample, Group, OS_Time, OS_Status, Age, Batch, Tissue, PatientID) %>%
    column_to_rownames("Sample")
  mf$Cohort_ID <- tolower(gsub("[^A-Za-z0-9]", "", batch_name))
  cm <- intersect(colnames(expr), rownames(mf))
  message(sprintf("   -> %s : %d samples / %d patients", batch_name, length(cm),
                  length(unique(mf[cm, "PatientID"]))))
  message("   ⚠️ [UC] 생존 미제공 → Cox 기여 0")
  list(expr = expr[, cm, drop = FALSE], meta = mf[cm, , drop = FALSE])
}


get_groups_gse263588 <- function(d) {
  out <- d %>% dplyr::select(Sample, title) %>%
    mutate(Group = case_when(
      str_detect(title, regex("normal tissue", ignore_case = TRUE)) ~ "Normal",
      str_detect(title, regex("recurr|relapse", ignore_case = TRUE)) ~ "Recurrence",
      str_detect(title, regex("GBM cell line|primary tumor", ignore_case = TRUE)) ~ "Primary",
      TRUE ~ "Excluded"
    )) %>% dplyr::select(Sample, Group)
  # [FIX-263588-AUDIT 261017i] GEO 특성 'cell line'(Primary · Recurrent · Normal)과 title 규칙을 맞춰 보고, 판정표를 로그로 남긴다
  #   진단 261017: 특성 'cell line' = Primary 41 · Normal 4 · Recurrent 4 (49) 인데 파이프라인은 Normal 4 · Primary 28 (32 표본) 을 읽었다
  #   title 에 'recurr' 가 없으면 재발 세포주가 Primary 로 들어간다 → 특성이 Recurrent 면 Recurrence (N-P 축에서는 빠진다)
  #   title 규칙과 특성이 Normal ↔ 종양으로 엇갈리면 Excluded. 특성으로 Primary · Normal 을 새로 늘리지는 않는다.
  .ch <- grep("^characteristics_ch1", colnames(d), value = TRUE)
  .kv <- function(rx) {
    o <- rep(NA_character_, nrow(d))
    for (cl in .ch) {
      v <- as.character(d[[cl]]); k <- tolower(trimws(sub(":.*$", "", v)))
      h <- is.na(o) & !is.na(v) & grepl(":", v, fixed = TRUE) & grepl(rx, k)
      o[h] <- trimws(sub("^[^:]*:", "", v[h]))
    }
    o
  }
  .cl <- tolower(.kv("^cell line$")); .g0 <- out$Group
  out$Group[grepl("^recurr", .cl)] <- "Recurrence"
  out$Group[(.g0 == "Normal" & grepl("^(primary|recurr)", .cl)) | (.g0 == "Primary" & grepl("^normal", .cl))] <- "Excluded"
  .df <- as.data.frame(table(title_rule = .g0, cell_line = .kv("^cell line$"), treatment = .kv("^treatment"),
                             useNA = "ifany"), stringsAsFactors = FALSE)
  .df <- .df[.df$Freq > 0, , drop = FALSE]
  message(sprintf("   [263588] title 규칙 / cell line / treatment (%d 표본): %s", nrow(d),
                  paste(sprintf("%s/%s/%s=%d", .df$title_rule, .df$cell_line, .df$treatment, .df$Freq), collapse = " · ")))
  .chg <- .g0 != out$Group
  message(sprintf("   [263588] 특성 'cell line' 로 바꾼 판정 %d개%s", sum(.chg),
                  if (any(.chg)) paste0(": ", paste(names(table(paste(.g0[.chg], out$Group[.chg], sep = "→"))),
                                                   as.integer(table(paste(.g0[.chg], out$Group[.chg], sep = "→"))),
                                                   sep = " ", collapse = " · ")) else " (title 규칙과 일치)"))
  out
}

get_groups_gse145645 <- function(d) {
  d %>% dplyr::select(Sample, title) %>% 
    mutate(Group = case_when(
      str_detect(title, regex("Normal brain tissue", ignore_case = TRUE)) ~ "Normal",
      str_detect(title, regex("recurr|relapse", ignore_case = TRUE)) ~ "Recurrence",
      str_detect(title, regex("Primary GBM", ignore_case = TRUE)) ~ "Primary",
      TRUE ~ "Excluded"
    )) %>% dplyr::select(Sample, Group)
}

# --- 4. [실행] 데이터 로드 ---
message("\n--- 4. 데이터 로드 시작 (Data Loading) ---")

# ══════════════════════════════════════════════════════════════════════════
# [P-12] 경로 및 코호트 계획 (Single Source of Truth)
# pan-cancer 확장 시 이 블록만 교체한다. 본문 코드는 키만 참조한다.
# ══════════════════════════════════════════════════════════════════════════
p_tcga      <- "D:/TCGA-GBM"
p_cgga325   <- "D:/cgga/325"
p_cgga693   <- "D:/cgga/693"
p_cgga_norm <- "D:/cgga/cgga ctrl"
p_cptac3    <- "D:/CPTAC-3"                          # [신규]
p_geo119834 <- "D:/GEO(GBM)/119834(분석대상)" 
p_geo301596 <- "D:/GEO(GBM)/301596(분석대상)"
p_geo139533 <- "D:/GEO(GBM)/139533"                  # [EXP-DB] 통합형 GEO_PATHS 와 동일
p_geo155434 <- "D:/GEO(GBM)/155434"                  # [EXP-DB]
p_geo263588 <- "D:/GEO(GBM)/263588(분석대상, 환자유래)"
p_geo121720 <- "D:/GEO_Manual_Downloads"             # [경로 수정] 실제 파일이 존재하는 매뉴얼 다운로드 폴더

f_annot <- file.path(p_geo119834, "Human.GRCh38.p13.annot.tsv.gz")

# ══════════════════════════════════════════════════════════════════════════
# [P-19b] 마이크로어레이 독립 검증 설정
#   CONFIG 체계 미이식 상태 → CONFIG$extval 대신 ARRAY_CFG 직접 선언.
#   %||% 도 정의되어 있지 않으므로 함께 선언한다.
# ══════════════════════════════════════════════════════════════════════════
`%||%` <- function(a, b) if (is.null(a) || length(a) == 0) b else a

ARRAY_CFG <- list(
  run  = TRUE,
  dirs = c("D:/GEO(GBM)", "D:/GEO_Manual_Downloads"),
  # [ARR] 외부검증 2 — 통합형 ARR-2 대상 전량 (COHORT_PLAN$external2 와 동일해야 한다)
  #  [FIX-ARR-CFG 261017i] 아래 설명을 진단 결과(External_label_diag_261017)로 고침 — 구 설명의 N5 · 생존 · N0 는 파일과 달랐다
  #  GSE16011  : Affy (Brainarray ENTREZG CDF) · 논문상 정상 뇌 8 · series_matrix 미확보 — 받은 뒤 생존 · IDH 특성 확인
  #  GSE108474 : Affy U133+2 · 550 표본 중 8 은 발현값이 전부 NA · GBM 228 · 구 규칙의 정상 0 · series_matrix 에 생존 없음
  #              (REMBRANDT 생존은 GSE108476 의 별도 임상표 — 붙이기 전에는 C 검정 미실행)
  #  GSE111260 : Affy Exon ST · pGBM 36 · AII 26 · sGBM 5 · 대조 3 = 개인 1 + 상업용 pooled 2 (ARR-3 배제) · 생존 없음
  #  GSE25632  : Illumina · mRNA(GPL6884) 파일은 GBM 21 뿐 · 정상 뇌 5 는 miRNA 어레이(GPL8179) 파일에만 → N-P 대비 불가
  #              Beijing Tiantan(CGGA 주도 기관) → ARR-5 누수 검사 대상
  gse  = c("GSE16011", "GSE108474", "GSE111260", "GSE25632"),
  # [FIX-ARR-CLIN 261017j] series_matrix 에 생존이 없는 코호트의 보충 임상표 — 파일 이름 정규식 (dirs 아래 어디든, txt · tsv · csv · xlsx · gz)
  #   REMBRANDT: GEO GSE108476(SuperSeries) 보충 파일 중 이름에 clinical 이 든 표를 D:/GEO_Manual_Downloads 에 받아 둔다
  clin = c(GSE108474 = "(GSE108476|GSE108474|REMBRANDT).*clinic"),
  # [FIX-ARR-COMM 261017j] 상업용으로 구매한 RNA 를 정상에서 뺀다 — ARR-3(pooled RNA 배제)과 같은 원칙
  #   GSE16011 정상 8 = Erasmus MC 4 · Dutch Brain Bank 3 · 구매 1 (Qiagen) — Gravendeel 2009 Cancer Res Methods
  #   TRUE: 정상 표본의 제목 · 특성 · source 에 Qiagen · commercial · purchased 가 있으면 Excluded_commercialRNA  ·  FALSE: 정상으로 둔다
  exclude_commercial = TRUE,
  # [FIX-ARR-ALT 261017l] series_matrix 값이 발현값 정합 점검에 실패한 코호트는 제출자가 따로 올린 발현 행렬을 쓴다 (행 · 열 형식은 자동 판별)
  #   REMBRANDT GSE108474: series_matrix XIST ↔ Y 유전자 r = 0.07 (542 표본 · 정상이면 강한 음수) · 학습셋과 최대 상관 0.09~0.12 (다른 어레이 0.69~0.73)
  #   → 보충 파일 GSE108474_REMBRANDT_GeneExpression.txt + GSE108474_REMBRANDT_biospecimen_mapping_GEO.txt (D:/GEO_Manual_Downloads)
  #   Gusev 2018 Sci Data Methods: 발현값을 gene-based custom CDF 로 만들었다 — series_matrix 의 GPL570 프로브 이름과 맞지 않는 이유일 수 있다
  #   series_matrix 에서 값이 전부 NA 인 8 어레이(GSM2899720~27)는 제출자 QC 탈락으로 보고 계속 뺀다
  # [FIX-ARR-RELABEL 261018n] 이 가공 행렬은 값과 행 이름이 어긋나 있다 — 값은 HG-U133 Plus 2.0 블록 순서 [AFFX 대조 62][U133A][U133B][Plus 신규],
  #   이름은 54,613 개를 한 줄로 정렬한 것 (diag_rembrandt_blocks_261018: 성별 유전자 프로브 간격 U133A −9,859 · U133B −9,387 = AFFX 62 − Plus 9,921 (+ 옛 ID 472))
  #   되돌린 뒤: XIST ↔ Y r −0.94 · XIST 프로브끼리 0.96 · ACTB·GAPDH 발현 상위 0.1% · 같은 유전자 프로브끼리 상관 0.33 (무작위 0.016) · 성별 상위 15 행 = XIST · RPS4Y1 · DDX3Y · KDM5D · USP9Y …
  #   Plus 신규 블록(9,921 중 값 있는 9,859)은 블록 안 순서를 되돌리지 못해(같은 유전자 프로브 상관 A–P 0.003 · B–P 0.028) 버린다 · AFFX 대조 62 행도 버린다
  #   expect = 이 규칙을 확인한 파일의 이름 종류별 개수 — 다르면 되돌리지 않는다 (그러면 정합 점검이 REMBRANDT 를 건너뛴다)
  alt = list(GSE108474 = list(expr = "GSE108474_REMBRANDT_GeneExpression", map = "GSE108474_REMBRANDT_biospecimen_mapping",
                              relabel = list(rule = "U133P2_blocks", head = 62L, sort = "C", drop_plus = TRUE,
                                             expect = c(S1 = 20, A2 = 21722, S2 = 473, B = 22477, P = 9921)))),
  # [FIX-ARR-QC 261017l] 정합 실패 기준 — XIST ↔ Y 유전자 상관이 이 값보다 크면(음의 상관이 약하면) 그 코호트의 검정을 모두 건너뛴다
  #   남녀가 섞인 코호트에서만 맞는 점검이다 — 한쪽 성별만 있는 코호트가 걸리면 로그의 r 을 확인하고 Inf 로 끈다
  qc_sex_r_max = -0.3
)

# ══════════════════════════════════════════════════════════════════════════
# [COHORT PREP] 코호트 확정 단계 — 암종별로 교체되는 유일한 블록
#
#   이 아래의 파이프라인(전처리·DEG·ML·BPWV-R)은 암종과 무관하게 동일하다.
#   벤치마크 시 다른 암종을 넣을 때 바꾸는 것은 이 블록과 COHORT_PLAN 뿐이다.
#
#   GBM 코호트 확정 기준 (WHO CNS 2021):
#     · 조직학  GBM / rGBM 만 (저등급 신경교종 배제)
#     · 등급    IV
#     · IDH     Wildtype (IDH-mutant astrocytoma grade 4 는 별개 질환)
#     · sGBM    배제 — 원발 GBM 의 재발이 아니라 저등급에서 진행한 것
#
#   타 암종 적용 시: 해당 암종의 현행 진단 기준으로 이 블록만 교체한다.
#   (예: TCGA-LUAD → 조직학 adenocarcinoma 확정, 분자 게이트 없음)
# ══════════════════════════════════════════════════════════════════════════
WHO2021_GATE <- TRUE
KEEP_NA_IDH  <- FALSE

COHORT_PLAN <- list(
  cancer   = "TCGA-GBM",
  track    = "N-R",   # [NR]
  # ══════════════════════════════════════════════════════════════════════════
  # [PLAN-UNI] 통합형(GBM_분석_3-class_통합형_시험코드2_26_06_29) 층 구조를 따른다
  #   N-P(11-3.5) · P-R(13-3.5) · 3-class(통합형) 세 스크립트가 같은 TRAIN 을 쓴다.
  #   층 정의는 통합형 본문(R4 · W1 · ARR) 기준. 머리말의 external①/② 표기는 구버전.
  #
  #   L1 TRAIN      : ComBat · DEG · Cox · ML · BPWV 적합 대상
  #   L2 HOLDOUT    : [EXP-DB] 폐지. cgga325 는 TRAIN 으로 편입 (P-R Recurrence +15)
  #                   대신 P-R 외부검증은 GSE139533(R41) · GSE155434(R18) 가 맡는다 (외부 R 59 > 15)
  #   ★데이터베이스 확대 ≠ 학습 확대★ 외부검증 코호트도 전부 로드·정규화·저장된다(DB 편입).
  #     역할(train/external) 은 분석 용도만 정한다. 트랙별 조직 외부검증은 반드시 남긴다:
  #       N-P : geo121720 (N4/P60, 조직)        P-R : geo139533 · geo155434 (조직)
  #   외부검증 1    : GEO RNA-seq (L3_External). 축(axis) 으로 검증 가능 대비를 표시
  #                   D1 = N·P 보유 / D2 = P·R 보유 / P_only = Primary 만
  #   외부검증 2    : 마이크로어레이 — 순위 기반 전용. Part 1 에서 로드하지 않는다(ARR 모듈)
  #   OBSERVE       : GSE301596 tumor-free SVZ — 별도 RDS 로 격리, 어떤 성능 주장에도 불사용
  # ══════════════════════════════════════════════════════════════════════════
  train     = c("tcga", "cgga325", "cgga693", "cgga_norm", "cptac3", "geo301596_train"),   # [EXP-DB]
  holdout   = character(0),                                                              # [EXP-DB] 폐지

  # ── 교차검증: 환자 단위 그룹 CV (물리 분할 없음) ──
  holdout_mode  = "cv",
  cv_folds      = 5,
  cv_repeats    = 20,
  holdout_ratio = 0.30,

  external1 = c("geo263588", "geo121720", "geo301596_ext", "geo119834",
                "geo139533", "geo155434"),                                               # [EXP-DB]
  external1_axis = c(geo263588 = "D1", geo121720 = "D1", geo301596_ext = "P_only",
                     geo119834 = "P_only", GSE255626 = "P_only",
                     geo139533 = "D2", geo155434 = "D2"),
  #   ★geo263588 주의★ Primary 28 이 환자유래 세포주다(조직 아님). Normal 4 는 조직.
  #     조직 vs 세포주 대비라 N-P AUC 는 과대평가된다 → 결과표 Evidence 에 명시.
  #   GSE255626 은 CSPMI 로더(EXTERNAL_COHORTS)로 들어온다. 'Normal' 15 는 GBM 환자 조직이라 P_only.
  #   geo139533 : 다구역 샘플링(종양당 최대 10구역) — TumorID 단위 집계가 주분석
  #   geo155434 : featureCounts 엑손 — 캡처(RNA_Exome) 여부를 논문에 공시
  #   두 코호트 모두 생존 미제공 · Normal 없음 → P-R 전용. 로드 실패 시 P-R 트랙은 중단한다.

  eval_axis = "D3",   # [NR] N·R 보유 코호트만 평가 (현 외부검증1 에는 없음 → 전부 DB_only)
  external2 = c("GSE16011", "GSE108474", "GSE111260", "GSE25632"),
  #   통합형 ARR-2 대상. 스케일 통합 금지(어레이 logFC 상관 0.71 vs RNA-seq 0.99 — 통합형 시뮬레이션).
  #   코호트 내부 순위만 사용. ARR 모듈 이식 전까지 실행되지 않는다.

  observe   = character(0),   # GSE301596_OBS 는 all_cohort_list 에 넣지 않고 RDS 로 격리

  exclude   = list(
    TumorFree_SVZ   = "GSE301596 tumor-free SVZ 42 — 원저자 보고 7 gain/10 loss (전암). OBS RDS 로만 보존",
    NSC_GSC         = "GSE119834 내 배양 세포 NSC 9 · GSC 44 — 로더에서 배제 (조직 GBM 만 external1)",
    BrainAgg_121720 = "GSE121720 total_brain — 4개 엽 평균과 r=0.9942 인 파생 집계값",
    GSE111260_ctrl  = "상업용 pooled RNA 대조군 — ARR-3 이 배제"
  )
)

# ══════════════════════════════════════════════════════════════════════════
# [FIX-PATH] 암종 폴더를 경로 중간에 끼우지 않는다
#
#  P-12 가 data_dir 에 COHORT_PLAN$cancer 를 넣었으나, 하류 Script 2~N 의
#  13곳이 file.path(root_dir, "0_Base_Data") 를 하드코딩하고 있어
#  Part 1 저장 위치와 하류 조회 위치가 어긋났다.
#
#  암종 전환은 최상위 main_output_dir 하나만 바꾸는 방식으로 처리한다.
#    GBM  : "D:/Combined_Analysis_Results_v26_Normal-Recurrence DEG-ML(NR개량r)"
#    LUAD : "D:/Combined_Analysis_Results_LUAD"
#  이렇게 하면 root_dir · tourn_dir · deliverables_dir 이 전부 따라온다.
# ══════════════════════════════════════════════════════════════════════════
data_dir <- file.path(main_output_dir, "0_Base_Data")
dir.create(data_dir, recursive = TRUE, showWarnings = FALSE)

# ══════════════════════════════════════════════════════════════════════════
# [P-13] 코호트 로드 확대
# 역할과 무관하게 전부 로드한 뒤 Split으로 분기한다.
# base/ext 구분을 없애고 COHORT_PLAN이 유일한 역할 정의가 되게 한다.
# ══════════════════════════════════════════════════════════════════════════
.TG <- c("Normal", "Primary", "Recurrence")


# ══════════════════════════════════════════════════════════════════════════
# [P-28] WHO 2021 게이트 전역 스위치
#
#  세 코호트에 동일 기준을 적용한다. 한 코호트만 걸면 모집단이 달라져
#  배치효과와 생물학적 차이가 뒤섞인다.
#
#  ★실행 순서★
#    1차: WHO2021_GATE <- FALSE  → baseline (P-01~22 순환성 제거 효과 측정)
#    2차: WHO2021_GATE <- TRUE   → 게이트 효과 측정
#    3차: 두 결과의 top 20 순위 상관 비교
# ══════════════════════════════════════════════════════════════════════════
WHO2021_GATE <- TRUE      # FALSE 로 두면 게이트 전체 해제
# ══════════════════════════════════════════════════════════════════════════
# [FIX-IDH-NA] IDH 미상 취급 변경: 배제 → 잔존
#
#  실측 근거
#    TCGA        확정 Mutant 21 · 미상 44   ← rds 371명 vs meta 391샘플.
#                미상은 MAF 커버리지 밖이지 Mutant 가 아니다.
#    CGGA-693    확정 Mutant 49 · 미상 10
#    CPTAC-3     확정 Mutant 16 · 미상  8   ← covered 개념으로 구분 가능
#
#  FALSE 로 두면 "정보 없음"을 Mutant 로 취급해 TCGA 에서만 44명을 잃는다.
#  TRUE 는 확정 Mutant 만 배제하므로 세 코호트 기준이 통일된다.
#
#  ★IDH 축 자체를 끄지 않는다★ 끄면 확정 IDH-mutant 106명이 학습에 들어온다.
#    TCGA 는 조직학 게이트가 없어 IDH 가 유일한 필터다.
# ══════════════════════════════════════════════════════════════════════════
KEEP_NA_IDH  <- TRUE      # 확정 Mutant 만 배제. 미상은 잔존
# [FIX-UNIT] CGGA 3종(325 · 693 · Control_20) 공통 유전자 — FPKM→TPM 분모를 같은 유전자 집합으로 맞춘다
#   파일별 행 수가 달라(약 24k / 24k / 55k) 각자 합으로 나누면 Normal(Control_20)만 다른 분모를 갖는다.
#   같은 CGGA 배치 안에서 Normal 과 종양 사이에 인위적 차이가 생기므로 분모를 통일한다.
CGGA_TPM_UNIVERSE <- Reduce(intersect, lapply(c(
  file.path(p_cgga325,   "CGGA.mRNAseq_325.RSEM-genes.20200506.txt"),
  file.path(p_cgga693,   "CGGA.mRNAseq_693.RSEM-genes.20200506.txt"),
  file.path(p_cgga_norm, "CGGA_RNAseq_Control_20.txt")),
  function(f) { g <- data.table::fread(f, select = 1L)[[1]]; unique(g[!is.na(g) & g != ""]) }))
message(sprintf("   [FIX-UNIT] CGGA 공통 유전자 %d개 — FPKM→TPM 분모로 사용", length(CGGA_TPM_UNIVERSE)))

all_cohort_list <- list(
  tcga      = load_tcga_data_unified(p_tcga, target_groups = .TG,
                                     who2021_gate = WHO2021_GATE, keep_na_idh = KEEP_NA_IDH),
  cgga325   = load_cgga_data_unified(p_cgga325, "CGGA.mRNAseq_325.RSEM-genes.20200506.txt",
                                     "CGGA.mRNAseq_325_clinical.20200506.txt", "CGGA325",
                                     target_groups = .TG,
                                     who2021_gate = WHO2021_GATE, keep_na_idh = KEEP_NA_IDH),
  cgga693   = load_cgga_data_unified(p_cgga693, "CGGA.mRNAseq_693.RSEM-genes.20200506.txt",
                                     "CGGA.mRNAseq_693_clinical.20200506.txt", "CGGA693",
                                     target_groups = .TG,
                                     who2021_gate = WHO2021_GATE, keep_na_idh = KEEP_NA_IDH),
  cgga_norm = load_cgga_normal_simple(p_cgga_norm, "CGGA_RNAseq_Control_20.txt", "CGGA_Normal_20"),
  
  # ── [신규] CPTAC-3 ──
  #  통합형 근거: Cox event +130 (370→500), Normal +14 (배치 출처 3→4)
  #  N14 / P150 / R16 으로 3클래스 완비 → ComBat mod=~Group 추정 가능
  #  설계행렬 rank 6 / ncol 6 = full rank (통합형 검증 완료)
  cptac3    = load_cptac3_unified(p_cptac3,
                                  idh_file = file.path(p_cptac3, "CPTAC3_IDH.tsv"),
                                  keep_na_idh = KEEP_NA_IDH),   # [FIX-IDH]
  
  # ── [PLAN-UNI] 외부검증 1 (RNA-seq) · 역할은 COHORT_PLAN 이 정한다 ──
  geo263588 = load_geo_data(p_geo263588, "GSE263588_norm_counts_TPM_GRCh38.p13_NCBI.tsv.gz",
                            "GSE263588_series_matrix.txt.gz", f_annot, "GEO263588", get_groups_gse263588),
  
  # 👇 선생님께서 만들어두신 전용 Ensembl 로더 사용! (이 함수는 4개의 인자만 받습니다)
  geo121720 = load_gse121720_ensembl(p_geo121720, "GSE121720_RNAseq_expression_matrix_TPMs.txt.gz",
                                     "GSE121720_series_matrix.txt.gz", "GEO121720"),
  
  # ── GSE301596 은 아래 [PLAN-UNI] 블록에서 학습/외부/관찰로 분할된다 ──
  geo119834 = load_geo_data(p_geo119834, "GSE119834_norm_counts_TPM_GRCh38.p13_NCBI.tsv.gz",
                            "GSE119834_series_matrix.txt.gz", f_annot, "GEO119834", get_groups_gse119834),
  geo301596 = load_gse301596_symbol(p_geo301596, "GSE301596_TRANSCRIPTS_PER_MILLION.tsv.gz",
                                    "GSE301596_series_matrix.txt", "GEO301596", get_groups_gse301596),

  # ── [EXP-DB] P-R 외부검증 D2 (통합형 P9-2 · P9-3) ──
  geo139533 = tryCatch(load_gse139533_counts(p_geo139533, "GSE139533_mergede_protein_coding_counts.tab.gz",
                                             "GSE139533_series_matrix.txt.gz", "GEO139533", get_groups_gse139533),
                       error = function(e) { message("   ❌ [EXP-DB] GEO139533 로드 실패: ", e$message); NULL }),
  geo155434 = tryCatch(load_gse155434_exon(p_geo155434, "GSE155434_series_matrix.txt.gz",
                                           "GEO155434", get_groups_gse155434),
                       error = function(e) { message("   ❌ [EXP-DB] GEO155434 로드 실패: ", e$message); NULL })
)

# ── [EXP-DB] 로드 실패 처리 — ★조용히 빠지지 않는다★ ──
#   P-R 트랙은 두 코호트가 외부검증의 전부이므로 하나라도 실패하면 중단한다.
#   N-P 트랙은 두 코호트를 검증에 쓰지 않으므로(Normal 0) DB 편입만 포기하고 기록한다.
.exp_fail <- c("geo139533", "geo155434")[vapply(c("geo139533", "geo155434"),
                                                 function(k) is.null(all_cohort_list[[k]]), logical(1))]
if (length(.exp_fail)) {
  if (identical(COHORT_PLAN$track, "P-R"))
    stop("[EXP-DB] P-R 외부검증 코호트 로드 실패: ", paste(.exp_fail, collapse = ", "),
         " — 홀드아웃이 폐지되어 이 코호트 없이는 P-R 외부검증이 0개가 된다. 경로·패키지 확인 후 재실행")
  warning("[EXP-DB] N-P 트랙: ", paste(.exp_fail, collapse = ", "), " 로드 실패 → DB 편입 생략 (검증 영향 없음)")
  all_cohort_list[.exp_fail] <- NULL
  COHORT_PLAN$external1 <- setdiff(COHORT_PLAN$external1, .exp_fail)
}

# ── CPTAC3 필수 게이트 ──
if (is.null(all_cohort_list$cptac3) && "cptac3" %in% COHORT_PLAN$train)
  stop("[FATAL] CPTAC-3 로드 실패 — COHORT_PLAN$train 에 cptac3 가 있으므로 진행 불가.\n",
       "  확인: ", p_cptac3, " 아래 gdc_sample_sheet.*.tsv · clinical.tsv · */*star_gene_counts.tsv")

# ══════════════════════════════════════════════════════════════════════════
# [PLAN-UNI] GSE301596 분할 — 통합형 R0-auto(라벨 게이트) + R2-b(블록 배정)
#   게이트 통과 시: Normal 제공 환자 블록 → geo301596_train (학습)
#                   GBM 전용 환자 Primary → geo301596_ext (외부검증 1, P_only)
#   게이트 실패 시: 학습 편입 없이 N·P 전체를 geo301596_ext 로 (통합형과 동일 폴백)
#   tumor-free SVZ → GSE301596_OBS_isolated.rds (분석 경로 밖)
# ══════════════════════════════════════════════════════════════════════════
YS_GATE <- list(min_pid_rate = 0.80, min_normal = 8, min_primary = 30,
                min_deg = 436,      # 통합형 근거: 주 코호트 PvN DEG 4,362 의 10%
                min_dir_rate = 0.60, mode = "auto")   # "auto" | "force_on" | "force_off"
USE_YS_IN_TRAIN <- FALSE
.ys <- all_cohort_list$geo301596
all_cohort_list$geo301596 <- NULL
if (is.null(.ys)) stop("[PLAN-UNI] GSE301596 로드 실패 — TRAIN 계획에 geo301596_train 이 있어 진행 불가")
.ym <- as.data.frame(.ys$meta)
if (!"Assign" %in% names(.ym)) stop("[PLAN-UNI] GSE301596 Assign 부재 — get_groups_gse301596 확인")
.ys_gate <- "force_off"
if (YS_GATE$mode != "force_off") {
  .nN <- sum(.ym$Group == "Normal"); .nP <- sum(.ym$Group == "Primary")
  .pid_ok <- mean(!grepl("_UNK_", .ym$PatientID))
  .chk <- tryCatch({
    .sel <- rownames(.ym)[.ym$Group %in% c("Normal", "Primary")]
    .e2  <- .ys$expr[, .sel, drop = FALSE]
    .g2  <- factor(.ym[.sel, "Group"], levels = c("Normal", "Primary"))
    .e2  <- .e2[apply(.e2, 1, var, na.rm = TRUE) > 0, , drop = FALSE]
    .tt  <- limma::topTable(limma::eBayes(limma::lmFit(.e2, model.matrix(~ .g2))),
                            coef = 2, number = Inf, sort.by = "none")
    .nm  <- intersect(c("SNAP25","SYT1","NEFL","GABRA1","SLC12A5","SYN1","RBFOX3"), rownames(.tt))
    list(deg = sum(.tt$adj.P.Val < 0.05 & abs(.tt$logFC) > 1, na.rm = TRUE),
         dir = if (length(.nm) >= 3) mean(.tt[.nm, "logFC"] < 0) else NA_real_)
  }, error = function(e) list(deg = -1L, dir = NA_real_))
  .pass <- .nN >= YS_GATE$min_normal && .nP >= YS_GATE$min_primary &&
           .pid_ok >= YS_GATE$min_pid_rate && .chk$deg >= YS_GATE$min_deg &&
           (is.na(.chk$dir) || .chk$dir >= YS_GATE$min_dir_rate)
  .ys_gate <- sprintf("N=%d P=%d PID=%.0f%% DEG=%d 방향=%s → %s", .nN, .nP, 100 * .pid_ok, .chk$deg,
                      if (is.na(.chk$dir)) "NA" else sprintf("%.0f%%", 100 * .chk$dir),
                      if (.pass) "PASS" else "FAIL")
  USE_YS_IN_TRAIN <- .pass || YS_GATE$mode == "force_on"
}
message(sprintf("   [PLAN-UNI] GSE301596 게이트: %s | USE_YS_IN_TRAIN = %s", .ys_gate, USE_YS_IN_TRAIN))

.ys_part <- function(sel, cid, batch) {
  m <- .ym[sel, , drop = FALSE]; m$Cohort_ID <- cid; m$Batch <- batch
  list(expr = .ys$expr[, rownames(m), drop = FALSE], meta = m)
}
if (USE_YS_IN_TRAIN) {
  all_cohort_list$geo301596_train <- .ys_part(.ym$Assign == "TRAIN",  "geo301596_train", "GSE301596_YS")
  all_cohort_list$geo301596_ext   <- .ys_part(.ym$Assign == "EXTVAL", "geo301596_ext",   "GSE301596_EXT")
} else {
  COHORT_PLAN$train <- setdiff(COHORT_PLAN$train, "geo301596_train")
  COHORT_PLAN$external1_axis["geo301596_ext"] <- "D1"
  all_cohort_list$geo301596_ext <- .ys_part(.ym$Group %in% c("Normal", "Primary"),
                                            "geo301596_ext", "GSE301596_EXT")
  message("   ⚠️ [PLAN-UNI] 게이트 실패 — GSE301596 은 외부검증 전용 (N·P 전체, D1)")
}
.obs <- .ym$Assign == "OBSERVE"
if (any(.obs)) {
  saveRDS(.ys_part(.obs, "geo301596_obs", "GSE301596_OBS"),
          file.path(data_dir, "GSE301596_OBS_isolated.rds"))
  message(sprintf("   [PLAN-UNI] tumor-free SVZ %d샘플 → GSE301596_OBS_isolated.rds (분석 경로 밖)", sum(.obs)))
}
message(sprintf("   [PLAN-UNI] GSE301596 → train %d · ext %d · obs %d",
                if (USE_YS_IN_TRAIN) ncol(all_cohort_list$geo301596_train$expr) else 0L,
                ncol(all_cohort_list$geo301596_ext$expr), sum(.obs)))

# ══ [DB-META] 전 코호트 메타 정규화 적용 — 병합·Split·Step 7·DB 가 모두 정규화본을 쓴다 ══
message("\n--- 🧾 [DB-META] 메타데이터 정규화 ---")
for (.k in names(all_cohort_list)) {
  .m0 <- as.data.frame(all_cohort_list[[.k]]$meta)
  .had_sample <- "Sample" %in% names(.m0)
  .h <- harmonize_meta(.m0, .k)
  for (.c in c("Age_orig", "OS_Time_orig")) if (.c %in% names(.h)) .h[[.c]] <- as.character(.h[[.c]])   # bind_rows 타입 충돌 방지
  if (!.had_sample) { rownames(.h) <- .h$Sample; .h$Sample <- NULL }
  all_cohort_list[[.k]]$meta <- .h
}
HARMON_AUDIT_TBL <- dplyr::bind_rows(HARMON_AUDIT)
.age_fix <- HARMON_AUDIT_TBL$Cohort[HARMON_AUDIT_TBL$Column == "Age" & HARMON_AUDIT_TBL$N_unit_converted > 0]
if (length(.age_fix)) message(sprintf("   ⚠️ [DB-META] Age 일→년 변환: %s", paste(.age_fix, collapse = ", ")))
# ══════════════════════════════════════════════════════════════════════════
# [OS-REC 개량6 · 2026-10-12] 재발 표본 생존 시계 통일 — 시간 0 = 분석한 표본을 얻은 시점
#   10/12 진단(diag_os_origin_recurrence.R):
#     CGGA       재발 OS = 재발 수술부터 — 원발 대비 중앙값 비 0.74 · 0.64 · 6개월 생존 0.67 · 0.66 (원발 0.88)
#     TCGA·CPTAC 재발 OS = 첫 진단부터(GDC index) — 비 1.09 · 1.45 · 6개월 생존 0.92 · 1.00 (재발 수술까지 살아야 표본이 생김)
#     → 재발 Cox 표본 123개 중 CGGA 95개와 TCGA·CPTAC 28개의 시계가 달랐고, 뒤쪽에 불멸 시간이 들어 있었다
#   처리: TCGA·CPTAC '재발' 표본만 OS = OS − 첫 재발(진행)일 (GDC days_to_recurrence · days_to_progression 중 가장 이른 양수)
#         · 재발 표본 수술일(days_to_sample_procurement)은 GDC 에 비어 있어 첫 재발일로 대신한다
#         · 재발일이 없거나 OS 이후면 그 표본의 OS 를 NA 로 → 생존 단계(Cox · 생존 축 · C-index)에서만 빠지고 DEG · ML 에는 그대로
#         · 원발 표본 · CGGA 는 값 그대로 (원발 수술 ≈ 진단 · CGGA 재발은 이미 재발 수술 기준)
#   기록: OS_Time_dx(원래 값) · OS_Rec_Days · OS_Rec_Source · OS_Origin 열 + 0_Base_Data/OS_REC_Audit_Recurrence.tsv
#   세 트랙(11·12·13)이 같은 TRAIN 을 쓰므로 세 스크립트 모두 같은 처리 (N-P 는 원발만 생존에 써서 결과 영향 없음)
#   OS_REC_HARMONIZE <- FALSE 로 두면 개량5 와 같은 동작 (비교용)
# ══════════════════════════════════════════════════════════════════════════
OS_REC_HARMONIZE <- TRUE
.gdc_first_rec <- function(root, id12 = FALSE) {
  fs <- list.files(root, pattern = "^(clinical|follow_up)\\.tsv$", recursive = TRUE, full.names = TRUE)
  if (!length(fs)) return(NULL)
  x <- data.table::rbindlist(lapply(fs, function(f) {
    d <- data.table::fread(f, colClasses = "character", showProgress = FALSE, na.strings = c("", "NA", "'--", "--"))
    idc <- grep("^cases\\.submitter_id$|^case_submitter_id$|^submitter_id$", names(d), value = TRUE)[1]
    rc  <- grep("days_to_(recurrence|progression)$", names(d), value = TRUE)
    if (is.na(idc) || !length(rc)) return(NULL)
    data.table::rbindlist(lapply(rc, function(cn) data.table::data.table(
      Case = as.character(d[[idc]]), Source = cn, Days = suppressWarnings(as.numeric(d[[cn]])))))
  }), fill = TRUE)
  if (!nrow(x)) return(NULL)
  x <- x[!is.na(Case) & nzchar(Case) & is.finite(Days) & Days > 0]
  if (id12) x[, Case := substr(Case, 1, 12)]
  data.table::setorder(x, Case, Days)
  as.data.frame(x[, .SD[1], by = Case])
}
if (isTRUE(OS_REC_HARMONIZE)) {
  message("\n--- ⏱️ [OS-REC] 재발 표본 생존 시계 통일 (시간 0 = 표본을 얻은 시점) ---")
  .osrec_aud <- list()
  for (.k in intersect(c("tcga", "cptac3"), names(all_cohort_list))) {
    .m <- all_cohort_list[[.k]]$meta
    .is_r <- .m$Group %in% "Recurrence"
    .m$OS_Time_dx <- .m$OS_Time; .m$OS_Rec_Days <- NA_real_; .m$OS_Rec_Source <- NA_character_
    .m$OS_Origin <- ifelse(.m$Group %in% "Normal", NA_character_, "diagnosis (= primary surgery)")
    if (any(.is_r)) {
      .root <- if (.k == "tcga") p_tcga else p_cptac3
      .rec <- tryCatch(.gdc_first_rec(.root, id12 = (.k == "tcga")),
                       error = function(e) { message("   ⚠ [OS-REC] ", .k, " 재발일 읽기 실패: ", conditionMessage(e)); NULL })
      .pid <- as.character(.m$PatientID); if (.k == "tcga") .pid <- substr(.pid, 1, 12)
      .hit <- if (is.null(.rec)) rep(NA_integer_, nrow(.m)) else match(.pid, .rec$Case)
      .m$OS_Rec_Days[.is_r]   <- if (is.null(.rec)) NA_real_ else .rec$Days[.hit[.is_r]]
      .m$OS_Rec_Source[.is_r] <- if (is.null(.rec)) NA_character_ else .rec$Source[.hit[.is_r]]
      .post <- .m$OS_Time_dx - .m$OS_Rec_Days
      .ok   <- .is_r & is.finite(.post) & .post > 0
      .m$OS_Time[.is_r]   <- ifelse(.ok[.is_r], .post[.is_r], NA_real_)
      .m$OS_Origin[.is_r] <- ifelse(.ok[.is_r], paste0("recurrence (GDC ", sub("^.*\\.", "", .m$OS_Rec_Source[.is_r]), ")"),
                                    "excluded from survival (no valid recurrence date)")
      .m$OS_days <- .m$OS_Time; .m$OS_months <- round(.m$OS_Time / 30.44, 2)
      .m$Has_Survival <- !is.na(.m$OS_days) & !is.na(.m$OS_event) & .m$OS_days > 0
      .m$Missing_Type[.is_r & !.ok] <- "SAMPLE_LEVEL"
      .osrec_aud[[.k]] <- data.frame(Cohort = .k, Sample = rownames(.m)[.is_r], PatientID = .m$PatientID[.is_r],
                                     OS_Status = .m$OS_Status[.is_r], OS_from_dx_d = .m$OS_Time_dx[.is_r],
                                     First_recurrence_d = .m$OS_Rec_Days[.is_r], Source = .m$OS_Rec_Source[.is_r],
                                     OS_from_recurrence_d = .m$OS_Time[.is_r], OS_Origin = .m$OS_Origin[.is_r],
                                     stringsAsFactors = FALSE)
      message(sprintf("   [OS-REC] %-6s 재발 표본 %d개 → 재발 기준 %d · 생존 단계 제외 %d (재발일 없음 또는 OS 이후)",
                      .k, sum(.is_r), sum(.ok), sum(.is_r & !.ok)))
    }
    all_cohort_list[[.k]]$meta <- .m
  }
  for (.k in intersect(c("cgga325", "cgga693"), names(all_cohort_list))) {   # 10/12 진단: 이미 재발 수술 기준 — 값은 그대로, 출처만 기록
    .m <- all_cohort_list[[.k]]$meta
    .m$OS_Time_dx <- NA_real_; .m$OS_Rec_Days <- NA_real_; .m$OS_Rec_Source <- NA_character_
    .m$OS_Origin <- ifelse(.m$Group %in% "Recurrence", "recurrence surgery (CGGA)", "primary surgery (CGGA)")
    all_cohort_list[[.k]]$meta <- .m
  }
  OS_REC_AUDIT <- dplyr::bind_rows(.osrec_aud)
  if (nrow(OS_REC_AUDIT)) {
    print(OS_REC_AUDIT, row.names = FALSE)
    try(data.table::fwrite(OS_REC_AUDIT, file.path(data_dir, "OS_REC_Audit_Recurrence.tsv"), sep = "\t", bom = TRUE), silent = TRUE)
    .okr <- is.finite(OS_REC_AUDIT$OS_from_recurrence_d)
    message(sprintf("   [OS-REC] TCGA·CPTAC 재발 %d개: 첫 진단 기준 중앙 %.1f개월 → 재발 기준 중앙 %.1f개월 (변환 %d · 생존 단계 제외 %d)",
                    nrow(OS_REC_AUDIT), median(OS_REC_AUDIT$OS_from_dx_d, na.rm = TRUE) / 30.44,
                    median(OS_REC_AUDIT$OS_from_recurrence_d, na.rm = TRUE) / 30.44, sum(.okr), sum(!.okr)))
  }
} else message("   [OS-REC] 꺼짐 (OS_REC_HARMONIZE = FALSE) — 개량5 와 같은 생존 시계")
# ══════════════════════════════════════════════════════════════════════════
# [TRACK-GATE] N-R 성립 조기 판정 — 세 트랙 공통 기준 (Normal ≥ 20 · Recurrence ≥ 8 · Primary ≥ 20)
# ══════════════════════════════════════════════════════════════════════════
.tg_tab <- do.call(rbind, lapply(intersect(COHORT_PLAN$train, names(all_cohort_list)), function(k) {
  m <- as.data.frame(all_cohort_list[[k]]$meta)
  data.frame(Cohort = k, Normal = sum(m$Group == "Normal", na.rm = TRUE),
             Primary = sum(m$Group == "Primary", na.rm = TRUE), Recurrence = sum(m$Group == "Recurrence", na.rm = TRUE))
}))
print(.tg_tab)
.tg_need <- c(Normal = 20, Primary = NA, Recurrence = 8)
.tg_have <- colSums(.tg_tab[, c("Normal", "Primary", "Recurrence")])
.tg_fail <- names(.tg_need)[!is.na(.tg_need) & .tg_have[names(.tg_need)] < .tg_need]
message(sprintf("   [TRACK-GATE] N-R | TRAIN %s", paste(sprintf("%s=%d", names(.tg_have), .tg_have), collapse = " · ")))
if (length(.tg_fail))
  stop(sprintf("[TRACK-GATE] N-R 불성립: %s 부족 (필요 %s)", paste(.tg_fail, collapse = ", "),
               paste(sprintf("%s≥%d", .tg_fail, .tg_need[.tg_fail]), collapse = ", ")))

# ── 계획 무결성 검사 ──
.missing <- setdiff(COHORT_PLAN$train, names(all_cohort_list))
if (length(.missing))
  stop("[FATAL] TRAIN 선언 코호트 미로드: ", paste(.missing, collapse = ", "))
if (length(intersect(COHORT_PLAN$train, c(COHORT_PLAN$holdout, COHORT_PLAN$external1))))
  stop("[FATAL] TRAIN 과 HOLDOUT/외부검증1 이 겹칩니다.")   # [PLAN-UNI]
if (length(intersect(COHORT_PLAN$holdout, COHORT_PLAN$external1)))
  stop("[FATAL] HOLDOUT 과 외부검증1 이 겹칩니다.")

message(sprintf("   [PLAN] %s %s | train=%d | holdout=%d | external1=%d | external2(array)=%d",
                COHORT_PLAN$cancer, COHORT_PLAN$track,
                length(COHORT_PLAN$train), length(COHORT_PLAN$holdout),
                length(COHORT_PLAN$external1), length(COHORT_PLAN$external2)))
message("-> 모든 데이터셋이 메모리에 로드되었습니다. 병합 단계로 이동합니다.")

### ======================================================================================= ###
### [Part 1-E] 데이터 병합 (Merge) & ComBat (v34.1 - 데이터 형식 및 순서 완벽 보정판)
### ======================================================================================= ###

# --- 1. [먼저 정의] 시각화 함수 정의 (함수 미찾음 에러 방지) ---
# --- 1. [수정됨] 시각화 함수 정의 (중복 컬럼 에러 방지) ---
# --- 1. [최종 수정] 시각화 함수 정의 (slice_sample 에러 및 중복 컬럼 완벽 방어) ---
draw_pca_box <- function(mat, meta, title_prefix) {
  # (1) PCA 수행
  valid_genes <- apply(mat, 1, var, na.rm = TRUE) > 0
  pca_res <- prcomp(t(mat[valid_genes, ]), scale. = TRUE)
  
  # PCA 결과를 데이터프레임으로 변환
  pca_df <- as.data.frame(pca_res$x) %>% 
    rownames_to_column("Sample")
  
  # meta에 이미 Sample 컬럼이 있으므로 바로 조인
  pca_df <- pca_df %>% 
    left_join(meta, by="Sample")
  
  p_pca <- ggplot(pca_df, aes(x=PC1, y=PC2, color=Batch, shape=Group)) + 
    geom_point(size=2, alpha=0.7) +
    theme_bw() + 
    labs(title=paste(title_prefix, "PCA"), subtitle="Color by Batch, Shape by Group")
  
  # (2) Boxplot용 샘플 추출
  set.seed(123)
  # [수정 지점] n = 10으로 고정합니다. 
  # dplyr는 샘플이 10개보다 적은 그룹은 알아서 모든 샘플을 가져오므로 안전합니다.
  meta_sub <- meta %>% 
    group_by(Batch) %>% 
    slice_sample(n = 10) %>% 
    ungroup()
  
  samp_subset <- intersect(meta_sub$Sample, colnames(mat))
  
  df_long <- mat[, samp_subset, drop=FALSE] %>% as.data.frame() %>% 
    pivot_longer(everything(), names_to="Sample", values_to="Expr") %>%
    left_join(meta, by="Sample")
  
  p_box <- ggplot(df_long, aes(x=Sample, y=Expr, fill=Batch)) +
    geom_boxplot(outlier.shape=NA) +
    theme_bw() + 
    theme(axis.text.x = element_blank(), axis.ticks.x = element_blank()) +
    labs(title=paste(title_prefix, "Expression"), y="Log2 Expression")
  
  return(list(pca=p_pca, box=p_box))
}

# --- 2. Base Cohort 병합 실행 (TCGA + CGGA) ---
message("\n--- 6. Base Cohort 병합 및 데이터 형식 통일 중 ---")

# ══════════════════════════════════════════════════════════════════════════
# [P-15] 유전자 교집합은 TRAIN에서만 결정
#   test 코호트를 교집합에 참여시키면 test 정보가 feature 공간에 새어든다.
#   test 는 TRAIN 교집합에 맞춰 정렬만 하고, 결손은 NA 로 채운 뒤 기록한다.
# ══════════════════════════════════════════════════════════════════════════
.train_ids <- intersect(COHORT_PLAN$train, names(all_cohort_list))
stopifnot("[P-15] TRAIN 코호트가 all_cohort_list 에 없음" = length(.train_ids) > 0)

common_genes <- Reduce(intersect,
                       lapply(all_cohort_list[.train_ids], function(d) rownames(d$expr)))
message(sprintf("   [P-15] TRAIN(%s) 교집합 = %d",
                paste(.train_ids, collapse = "/"), length(common_genes)))
if (length(common_genes) < 5000)
  warning(sprintf("⚠️ [P-15] 교집합 %d개 — 심볼 정규화(P-19d/e) 커버리지 확인 필요",
                  length(common_genes)))

# ══════════════════════════════════════════════════════════════════════════
# [FIX-UNMEASURED-261005] 학습 코호트 안에서 분산이 0 인 유전자는 분석 대상에서 뺀다 (GBM · Benchmark 세 트랙 공통)
#   실측(260929f 점검): GDC STAR 계수(TCGA · CPTAC3)는 다른 유전자와 겹치거나 사본이 많은 유전자의 읽기를
#   '판단 불가'로 버린다. 그 결과 44개 유전자가 그 코호트 모든 표본에서 0 이었다 (ZNF593 · EVA1B · ADIRF 는
#   가닥 구분 계수에는 읽기가 있었음 — 발현이 없는 것이 아니라 측정 방식 탓). 다른 코호트에서는 정상 값이라
#   학습셋 안에서 '측정 방식 차이'가 '발현 차이'로 잡히고, ComBat 은 배치 안 분산이 0 인 유전자를 보정하지
#   못한다("uniform expression within a single batch"). 260929 판 P-R 최종 마커 8개 전부 · N-P 1순위 RN7SK ·
#   N-R 의 NPFF 가 여기서 나왔다.
#   규칙: 학습 코호트(COHORT_PLAN$train) 중 하나라도 그 안에서 분산이 0(상수 · 전부 0 포함)이면 제외.
#         군 라벨 · 생존을 쓰지 않고, 외부검증 코호트는 판정에 쓰지 않는다(P-15 원칙). 제외 목록은 S15b 로 저장.
# ══════════════════════════════════════════════════════════════════════════
.um <- vapply(.train_ids, function(k) {
  m <- all_cohort_list[[k]]$expr[common_genes, , drop = FALSE]
  apply(m, 1, function(v) { v <- v[is.finite(v)]; length(v) < 2 || stats::var(v) == 0 })
}, logical(length(common_genes)))
.um <- matrix(.um, nrow = length(common_genes), dimnames = list(common_genes, .train_ids))
UNMEASURED_GENES <- common_genes[rowSums(.um) > 0]
.um_n <- colSums(.um)
message(sprintf("   [FIX-UNMEASURED] 학습 코호트 안 분산 0 유전자 %d개 제외 (%s) → 분석 대상 %d",
                length(UNMEASURED_GENES),
                if (any(.um_n > 0)) paste(sprintf("%s %d", names(.um_n), .um_n)[.um_n > 0], collapse = " · ") else "해당 없음",
                length(common_genes) - length(UNMEASURED_GENES)))
tryCatch({
  .um_tbl <- data.frame(
    Gene           = UNMEASURED_GENES,
    Constant_in    = vapply(UNMEASURED_GENES, function(g) paste(.train_ids[.um[g, ]], collapse = "/"), ""),
    Constant_value = vapply(UNMEASURED_GENES, function(g) {
      v <- all_cohort_list[[.train_ids[.um[g, ]][1]]]$expr[g, ]; v <- v[is.finite(v)]
      if (length(v)) signif(v[1], 4) else NA_real_ }, 0),
    stringsAsFactors = FALSE, row.names = NULL)
  writexl::write_xlsx(list(
    Excluded_Genes = .um_tbl,
    Per_Cohort     = data.frame(Cohort = names(.um_n), N_constant_genes = as.integer(.um_n)),
    Rule           = data.frame(Item  = c("규칙", "판정 코호트", "이유", "적용 시점"),
                                Value = c("학습 코호트 하나라도 그 안에서 분산 0(상수)이면 분석 대상에서 제외",
                                          paste(.train_ids, collapse = "/"),
                                          "측정 방식 때문에 한 코호트 안에서 상수인 유전자는 코호트 간 비교가 불가하고 ComBat 이 보정하지 못한다",
                                          "유전자 교집합 직후 · ComBat / DEG / ML 이전 (군 라벨 · 생존 미사용)"))),
    file.path(data_dir, "S15b_unmeasured_genes_excluded.xlsx"))
}, error = function(e) warning("[FIX-UNMEASURED] 제외 목록 저장 실패: ", conditionMessage(e)))
common_genes <- setdiff(common_genes, UNMEASURED_GENES)

.align <- function(m, tag) {
  miss <- setdiff(common_genes, rownames(m))
  if (length(miss)) {
    # [FIX-ALIGN] NA 대신 0 으로 채운다.
    #   log2(TPM+1) 스케일에서 0 은 "발현 없음"이며 유효한 값이다.
    #   NA 로 두면 PCA(svd) · ComBat · 상관 계산이 전부 실패한다.
    message(sprintf("   [P-15] %s: 결손 %d개 → 0 (log2 스케일 무발현)", tag, length(miss)))
    m <- rbind(m, matrix(0, length(miss), ncol(m),
                         dimnames = list(miss, colnames(m))))
  }
  m[common_genes, , drop = FALSE]
}

expr_list_filtered <- lapply(names(all_cohort_list), function(batch_name) {
  .align(all_cohort_list[[batch_name]]$expr, batch_name)
})
base_combined_expr <- do.call(cbind, expr_list_filtered)

# 2-3. 메타데이터 병합 및 형식 불일치 해결 (CRITICAL FIX)
meta_list_safe <- lapply(all_cohort_list, function(d) {
  df <- d$meta
  # Sample 컬럼이 없으면 행 이름을 가져옴
  if(!"Sample" %in% colnames(df)) {
    df <- df %>% rownames_to_column("Sample")
  }
  
  # 데이터 형식 강제 통일: character와 double이 섞여 발생하는 bind_rows 에러 차단
  cols_to_fix <- c("OS_Time", "OS_Status", "RFS_Time", "RFS_Status", "DES_Time", "DES_Status", "Age")
  for(col in cols_to_fix) {
    if(col %in% colnames(df)) {
      df[[col]] <- as.numeric(as.character(df[[col]]))
    }
  }
  return(df)
})

# 이제 에러 없이 병합 가능
base_combined_meta <- bind_rows(meta_list_safe)
rownames(base_combined_meta) <- make.unique(base_combined_meta$Sample)
base_combined_expr <- base_combined_expr[, base_combined_meta$Sample]

# ══════════════════════════════════════════════════════════════════════════
# [P-19f] 심볼 정규화 감사 — 커버리지 손실의 원인 추적용
#   P-19e 가 로더 5곳에서 SYMBOL_AUDIT 에 축적한 내용을 여기서 회수한다.
#   이 블록이 없으면 L186 의 <<- 결과가 그대로 버려진다.
# ══════════════════════════════════════════════════════════════════════════
if (length(SYMBOL_AUDIT)) {
  sym_audit <- do.call(rbind, SYMBOL_AUDIT)
  print(sym_audit)
  write_xlsx(sym_audit, file.path(data_dir, "S12_symbol_audit.xlsx"))
  
  .unm_rate <- sym_audit$Unmapped / sym_audit$N_input
  if (any(.unm_rate > 0.10))
    warning(sprintf("⚠️ [P-19f] 미매핑률 10%% 초과: %s. 어노테이션 판본 확인 필요",
                    paste(sym_audit$Cohort[.unm_rate > 0.10], collapse = ", ")))
}

# ══════════════════════════════════════════════════════════════════════════
# [P-23c] 스케일 판정 및 신규 코호트 감사
#   to_log2tpm 이 SCALE_AUDIT 에, load_cptac3_unified 가 NEWCOHORT_AUDIT 에
#   <<- 로 축적한 내용을 회수한다. 회수하지 않으면 그대로 버려진다.
# ══════════════════════════════════════════════════════════════════════════
if (length(SCALE_AUDIT)) {
  scale_tbl <- dplyr::bind_rows(SCALE_AUDIT)   # [FIX-UNIT] 선언형 행은 열이 더 많아 rbind 불가
  if (!"Declared_Unit" %in% names(scale_tbl)) scale_tbl$Declared_Unit <- NA_character_
  print(scale_tbl)
  write_xlsx(scale_tbl, file.path(data_dir, "S14_scale_audit.xlsx"))
  
  # ★fpkm_or_count 판정이 나오면 스케일 통일이 깨진 것★
  #   log2(TPM+1) 을 전제하는 F24_CV 의 분모 하한(floor=1.0)이 무의미해진다.
  .bad <- scale_tbl$Cohort[scale_tbl$Verdict == "fpkm_or_count" &
                           !(scale_tbl$Declared_Unit %in% "FPKM")]   # [FIX-UNIT] FPKM 선언 코호트는 정상
  if (length(.bad))
    warning(sprintf("⚠️ [P-23c] 스케일 오판정 가능: %s — 원자료 단위를 확인하십시오",
                    paste(.bad, collapse = ", ")))
}

if (length(NEWCOHORT_AUDIT)) {
  nc_tbl <- do.call(rbind, NEWCOHORT_AUDIT)
  print(nc_tbl)
  write_xlsx(nc_tbl, file.path(data_dir, "S15_newcohort_audit.xlsx"))
}



# ══════════════════════════════════════════════════════════════════════════
# [P-14] Split 배정

base_combined_meta$Split <- dplyr::case_when(
  base_combined_meta$Cohort_ID %in% COHORT_PLAN$train     ~ "train",       # [PLAN-UNI]
  base_combined_meta$Cohort_ID %in% COHORT_PLAN$holdout   ~ "holdout",
  base_combined_meta$Cohort_ID %in% COHORT_PLAN$external1 ~ "external1",
  base_combined_meta$Cohort_ID %in% COHORT_PLAN$observe   ~ "observe",
  TRUE ~ "unassigned"
)
if (any(base_combined_meta$Split == "unassigned"))
  stop("[FATAL] COHORT_PLAN에 배정되지 않은 코호트: ",
       paste(unique(base_combined_meta$Cohort_ID[base_combined_meta$Split == "unassigned"]),
             collapse = ", "))

# [FIX] 배정 누락 코호트 강제 중단 로직 복구
if (any(base_combined_meta$Split == "unassigned")) {
  stop("[FATAL] COHORT_PLAN에 배정되지 않은 코호트가 존재합니다: ",
       paste(unique(base_combined_meta$Cohort_ID[base_combined_meta$Split == "unassigned"]), collapse = ", "))
}

message("\n--- [Split] Split × Group ---");  print(table(base_combined_meta$Split, base_combined_meta$Group))

# ══════════════════════════════════════════════════════════════════════════
# [FIX-PID] 열 '존재' 가 아니라 값의 'NA 여부' 로 판정한다
#
#  기존 조건 !"PatientID" %in% colnames(...) 는 CPTAC-3 로더가 PatientID 를
#  만들기 때문에 bind_rows 직후 항상 FALSE 가 되어 한 번도 실행되지 않았다.
#  그 결과 TCGA·CGGA·GEO 전 코호트의 PatientID 가 NA 로 남았고,
#  caret::groupKFold 가 NA 를 '하나의 그룹' 으로 묶어 fold 를 붕괴시켰다.
#
#  CGGA 임상표에는 환자 연결 키가 없다(열: CGGA_ID | PRS_type | Histology | ...).
#  따라서 CGGA·GEO 는 샘플=환자 로 처리하고 PID_Source 에 그 사실을 남긴다.
# ══════════════════════════════════════════════════════════════════════════
if (!"PatientID" %in% colnames(base_combined_meta))
  base_combined_meta$PatientID <- NA_character_

.pid_na <- is.na(base_combined_meta$PatientID) | base_combined_meta$PatientID == ""
base_combined_meta$PID_Source <- ifelse(.pid_na, "FALLBACK_sample", "loader")
base_combined_meta$PatientID[.pid_na] <- base_combined_meta$Sample[.pid_na]

message("\n--- [FIX-PID] Cohort × PID_Source ---")
print(table(base_combined_meta$Cohort_ID, base_combined_meta$PID_Source))
message(sprintf("   [FIX-PID] 샘플 %d · 환자 %d (다중샘플 환자 %d명)",
                nrow(base_combined_meta),
                dplyr::n_distinct(base_combined_meta$PatientID),
                sum(table(base_combined_meta$PatientID) > 1)))
if (anyNA(base_combined_meta$PatientID))
  stop("[FATAL] PatientID 결측 잔존 — 로더 확인 필요")

# ── [Tissue_Region] Normal 의 출처·부위를 감사 가능하게 기록 ──
base_combined_meta$Tissue_Region <- dplyr::case_when(
  base_combined_meta$Group != "Normal"        ~ NA_character_,
  base_combined_meta$Cohort_ID == "tcga"      ~ "adjacent_normal_surgical",
  base_combined_meta$Cohort_ID == "cgga_norm" ~ "control_brain_unspecified",
  base_combined_meta$Cohort_ID == "cptac3"    ~ "unmatched_normal",
  base_combined_meta$Cohort_ID == "geo121720" ~ "postmortem_lobe",
  base_combined_meta$Cohort_ID %in% c("geo301596_train", "geo301596_ext") &
    base_combined_meta$Tissue %in% "Cortex"      ~ "cortex_patient_matched",      # [PLAN-UNI]
  base_combined_meta$Cohort_ID %in% c("geo301596_train", "geo301596_ext") &
    base_combined_meta$Tissue %in% "Control_SVZ" ~ "control_svz_nonGBM_patient",
  TRUE                                        ~ "other")
message("--- [Tissue_Region] Normal 출처 ---")
print(table(base_combined_meta$Tissue_Region, useNA = "no"))

message("\n--- [Split] Split × Group ---");  print(table(base_combined_meta$Split, base_combined_meta$Group))
message("--- [Split] Cohort × Group ---");  print(table(base_combined_meta$Cohort_ID, base_combined_meta$Group))

# ── Normal 재고 점검 ──
.n_normal_train <- sum(base_combined_meta$Split == "train" & base_combined_meta$Group == "Normal")
.n_src <- length(unique(base_combined_meta$Cohort_ID[
  base_combined_meta$Split == "train" & base_combined_meta$Group == "Normal"]))
message(sprintf("   [STOCK] TRAIN Normal = %d (출처 %d개)", .n_normal_train, .n_src))
if (.n_normal_train < 20)
  warning("⚠️ [STOCK] TRAIN Normal < 20. 홀드아웃은 물론 학습도 불안정할 수 있음")

# ══════════════════════════════════════════════════════════════════════════
# [P-14b] 홀드아웃 — Normal 재고에 따라 방식 분기
#   "cv"    : 물리적 분할 없이 환자 단위 반복 층화 CV의 out-of-fold 예측 사용.
#             표본이 작을 때 단일 홀드아웃보다 통계적으로 우월하며
#             데이터를 버리지 않으면서 분산 추정까지 얻는다.
#   "split" : 환자 단위 층화 물리 분할. Normal이 충분한 암종에서 사용.
# ══════════════════════════════════════════════════════════════════════════
if (identical(COHORT_PLAN$holdout_mode, "split")) {
  set.seed(if (exists("BPWV_SEED")) BPWV_SEED else 20260904)
  .ho_pts <- base_combined_meta %>% dplyr::filter(Split == "train") %>%
    dplyr::distinct(PatientID, Group) %>% dplyr::group_by(Group) %>%
    dplyr::slice_sample(prop = COHORT_PLAN$holdout_ratio) %>% dplyr::pull(PatientID)
  base_combined_meta$Split[base_combined_meta$Split == "train" &
                             base_combined_meta$PatientID %in% .ho_pts] <- "holdout"
  message(sprintf("   [HOLDOUT] split — %d samples (%d patients) 분리",
                  sum(base_combined_meta$Split == "holdout"), length(.ho_pts)))
} else {
  message(sprintf("   [HOLDOUT] cv — %d-fold × %d repeats (환자 단위 그룹 분할)",
                  COHORT_PLAN$cv_folds, COHORT_PLAN$cv_repeats))
  message("   ℹ️ 물리적 홀드아웃 없음. out-of-fold 예측으로 대체 (Normal 재고 부족)")
}

# ══════════════════════════════════════════════════════════════════════════
# [ALIGN-P 261031r] 기준 원발(anchor) 지정 — Group 보존 ComBat 을 대신하는 '원발 기준 정렬' 1단계
#   왜: 261026q 의 ComBat(mod = ~Group) 은 군 라벨을 넣어 코호트 효과를 추정한다. 군이 코호트마다 고르게
#       퍼져 있지 않아(정상 · 재발이 일부 코호트에만) 라벨이 보정 행렬에 스며든다 — 15 독립 평가에서 코호트 안
#       라벨을 섞어도 N-P 0.97 · N-R 1.00 으로 갈렸다 (Nygaard et al., Biostatistics 2016). 원발 기준 정렬은 0.48–0.51.
#   무엇: 코호트마다 원발 일부를 '기준 원발'로 정하고, 그 평균 · SD 로 코호트 전체를 정렬한다 (P-16b).
#         기준 원발은 정렬에만 쓰고 TRAIN(DEG · ML · 생존 · 2차)에서 뺀다. 같은 원발로 정렬과 분석을 함께 하면
#         분석 원발만 코호트 평균에 정확히 맞춰져, 다른 군과 '기준 평균 추정 오차' 만큼 인공 차이가 생긴다.
#   ALIGN_MODE — 세 트랙 공통 규칙 하나로 데이터에서 정한다 (트랙 이름으로 정하지 않는다)
#     규칙: 트랙의 두 군을 코호트 안에서 1:1 로 맞출 수 있으면 맞춘다. 버릴 수 있는 것은 원발뿐이다
#           (남는 원발은 기준으로 돌아가 정보가 버려지지 않는다). 그래서 조건은
#           ① 원발이 트랙의 한 군이고, ② 다른 군(X)을 가진 모든 학습 코호트에 원발이 'X 수 + ALIGN_MIN_ANCHOR' 이상 있을 것.
#     "match" — 조건 충족: 코호트마다 X 수만큼 원발을 분석에 남기고(코호트 안 1:1) 나머지 원발을 기준으로. X 는 하나도 버리지 않는다
#     "half"  — 조건 불충족: 코호트마다 원발 환자의 절반(무작위)을 기준으로. 코호트 구성 몫은 코호트 안 AUC 로 따로 본다
#     GBM 에서의 결과: P-R → match (재발이 있는 코호트마다 원발이 충분) · N-P → half (원발 없는 정상 코호트 cgga_norm)
#                      · N-R → half (원발이 트랙 군이 아님 — 원발은 정렬 기준으로만)
#   기준 원발이 ALIGN_MIN_ANCHOR 개 미만인 코호트(원발이 없는 cgga_norm 등)는 정렬할 수 없어 TRAIN 에서 뺀다.
#   배정은 환자 단위 · 시드 고정 (ALIGN_SEED). 감사표 = 0_Base_Data/ALIGN_Anchor_Audit.xlsx
# ══════════════════════════════════════════════════════════════════════════
ALIGN_SEED         <- 20261031
ALIGN_MIN_ANCHOR   <- 10      # 코호트당 최소 기준 원발 수 (평균 · SD 추정)
ALIGN_MIN_SD_RATIO <- 0.2     # 코호트 기준 SD 하한 = 통합 기준 SD × 0.2 (척도 배수 ≤ 5 — 거의 상수인 유전자의 증폭 방지)
ALIGN_TRACK_GROUPS <- switch(COHORT_PLAN$track %||% "N-P", "N-P" = c("Normal", "Primary"), "N-R" = c("Normal", "Recurrence"),
                             "P-R" = c("Primary", "Recurrence"), c("Normal", "Primary"))
ALIGN_RULE <- local({                                   # 공통 규칙 판정 (위 설명)
  tr  <- base_combined_meta$Split %in% "train"
  if (!"Primary" %in% ALIGN_TRACK_GROUPS)
    return(list(mode = "half", match_group = NA_character_, table = NULL,
                why = sprintf("원발이 %s 트랙의 군이 아니다 — 원발은 정렬 기준으로만 쓰고, 코호트 안 1:1 로 맞출 수 있는 군이 없다", COHORT_PLAN$track)))
  X   <- setdiff(ALIGN_TRACK_GROUPS, "Primary")
  tab <- table(base_combined_meta$Cohort_ID[tr], factor(base_combined_meta$Group[tr], levels = c("Normal", "Primary", "Recurrence")))
  chk <- data.frame(Cohort_ID = rownames(tab), N_X = as.integer(tab[, X]), N_Primary = as.integer(tab[, "Primary"]), stringsAsFactors = FALSE)
  chk <- chk[chk$N_X > 0, , drop = FALSE]
  chk$Need_Primary <- chk$N_X + ALIGN_MIN_ANCHOR
  chk$OK <- chk$N_Primary >= chk$Need_Primary
  if (all(chk$OK))
    list(mode = "match", match_group = X, table = chk,
         why = sprintf("%s 을 가진 학습 코호트 %d개 모두 원발 ≥ %s 수 + %d — 코호트 안 1:1", X, nrow(chk), X, ALIGN_MIN_ANCHOR))
  else
    list(mode = "half", match_group = X, table = chk,
         why = sprintf("%s 을 가진 코호트 중 원발이 모자란 곳: %s — 코호트 안 1:1 불가, 원발 절반 기준",
                       X, paste(sprintf("%s(%s %d · 원발 %d)", chk$Cohort_ID[!chk$OK], X, chk$N_X[!chk$OK], chk$N_Primary[!chk$OK]), collapse = ", ")))
})
ALIGN_MODE <- ALIGN_RULE$mode
message(sprintf("\n--- [ALIGN-P] 공통 규칙 판정: %s 트랙 → ALIGN_MODE = %s · %s", COHORT_PLAN$track, ALIGN_MODE, ALIGN_RULE$why))
if (!is.null(ALIGN_RULE$table)) print(ALIGN_RULE$table, row.names = FALSE)

align_assign_anchors <- function(m, mode = ALIGN_MODE, seed = ALIGN_SEED, min_anchor = ALIGN_MIN_ANCHOR,
                                 match_group = ALIGN_RULE$match_group) {
  tr <- m$Split %in% "train"                          # m 의 클래스(data.frame)는 그대로 둔다
  m$Align_Role <- ifelse(tr, "analysis", NA_character_)
  set.seed(seed)
  pick <- function(idx, n_target) {                      # 환자 단위로 섞어, 표본 수가 n_target 에 닿을 때까지
    if (n_target <= 0 || !length(idx)) return(integer(0))
    pid <- as.character(m$PatientID[idx]); up <- unique(pid); up <- up[sample.int(length(up))]
    cnt <- as.integer(table(pid)[up]); k <- max(1L, sum(cumsum(cnt) <= n_target))
    idx[pid %in% up[seq_len(k)]]
  }
  note <- character(0)
  for (cc in sort(unique(m$Cohort_ID[tr]))) {
    iP <- which(tr & m$Cohort_ID == cc & m$Group == "Primary")
    if (!length(iP)) next
    if (identical(mode, "match")) {
      nR   <- sum(tr & m$Cohort_ID == cc & m$Group == match_group)
      keep <- pick(iP, nR)                               # 분석에 남길 원발 (맞출 군 X 의 수만큼)
      anc  <- setdiff(iP, keep)
      if (length(anc) < min_anchor && length(iP) >= 2 * min_anchor) {
        anc  <- pick(iP, floor(length(iP) / 2))
        note <- c(note, sprintf("%s: 맞출 군 %d · 원발 %d — 1:1 로 남기면 기준이 %d개뿐이라 원발 절반을 기준으로 (이 코호트는 1:1 아님)",
                                cc, nR, length(iP), length(setdiff(iP, keep))))
      }
    } else {
      anc <- pick(iP, floor(length(iP) / 2))
    }
    m$Align_Role[anc] <- "anchor"
  }
  coh_tr <- sort(unique(m$Cohort_ID[tr]))
  n_anc  <- vapply(coh_tr, function(cc) sum(m$Align_Role %in% "anchor" & m$Cohort_ID == cc), 0L)
  no_anc <- coh_tr[n_anc < min_anchor]
  m$Align_Role[tr & m$Cohort_ID %in% no_anc] <- "no_anchor"        # 기준이 모자란 코호트는 통째로 제외
  m$Split[tr & m$Align_Role %in% "anchor"]    <- "anchor"
  m$Split[tr & m$Align_Role %in% "no_anchor"] <- "excluded_no_anchor"
  attr(m, "align_note") <- note
  m
}

base_combined_meta <- align_assign_anchors(base_combined_meta)
for (.n in attr(base_combined_meta, "align_note")) warning("[ALIGN-P] ", .n)
ALIGN_AUDIT <- local({
  m <- base_combined_meta[!is.na(base_combined_meta$Align_Role), , drop = FALSE]
  a <- as.data.frame(table(Cohort_ID = m$Cohort_ID, Group = m$Group, Role = m$Align_Role), stringsAsFactors = FALSE)
  a <- a[a$Freq > 0, , drop = FALSE]; names(a)[names(a) == "Freq"] <- "N"
  a[order(a$Cohort_ID, a$Group, a$Role), , drop = FALSE]
})
message(sprintf("\n--- [ALIGN-P] 코호트 × 군 × 역할 (모드 %s · analysis = TRAIN · anchor = 정렬 기준 전용 · no_anchor = 기준 없어 제외) ---",
                ALIGN_MODE))
print(stats::xtabs(N ~ Cohort_ID + GroupRole, data = transform(ALIGN_AUDIT, GroupRole = paste(Group, Role, sep = ":"))))
local({
  .need <- switch(COHORT_PLAN$track %||% "N-P", "N-P" = c("Normal", "Primary"), "N-R" = c("Normal", "Recurrence"),
                  "P-R" = c("Primary", "Recurrence"), c("Normal", "Primary"))
  .tr <- base_combined_meta$Split %in% "train"
  .n  <- table(factor(base_combined_meta$Group[.tr], levels = c("Normal", "Primary", "Recurrence")))
  message(sprintf("   [ALIGN-P] TRAIN 분석 %d (%s) · 기준 원발 %d · 기준 없어 제외 %d",
                  sum(.tr), paste(names(.n), as.integer(.n), sep = "=", collapse = " / "),
                  sum(base_combined_meta$Split %in% "anchor"), sum(base_combined_meta$Split %in% "excluded_no_anchor")))
  if (any(.n[.need] < 10))
    stop(sprintf("[FATAL] [ALIGN-P] 기준 원발을 뗀 뒤 %s 트랙의 군이 10 미만: %s — ALIGN_MODE · ALIGN_MIN_ANCHOR 확인",
                 COHORT_PLAN$track, paste(.need, as.integer(.n[.need]), sep = "=", collapse = " / ")))
})
ALIGN_METHOD <- data.frame(
  Item = c("Track", "ALIGN_MODE", "Rule_result", "Seed", "Min_anchor", "Min_SD_ratio", "Unit", "Anchor_use", "Transform", "Replaces"),
  Detail = c(COHORT_PLAN$track %||% NA_character_,
             paste(ALIGN_MODE, "— 규칙: 원발만 버려 두 군을 코호트 안 1:1 로 맞출 수 있으면 match, 아니면 half (세 트랙 공통)"),
             ALIGN_RULE$why, ALIGN_SEED, ALIGN_MIN_ANCHOR, ALIGN_MIN_SD_RATIO,
             "환자 단위 무작위 배정 · 코호트 = Cohort_ID",
             "정렬 기준으로만 쓴다 — TRAIN(DEG · ML · 생존 · 2차)에 들어가지 않는다 (Combined_*_ANCHOR 로 따로 보관)",
             "코호트 c · 유전자 g: x' = (x − 기준평균_cg) × (통합기준SD_g / max(기준SD_cg, 0.2 × 통합기준SD_g)) + 전체기준평균_g",
             "261026q ComBat(mod = ~Group) — 라벨 주입 (15 평가: 코호트 안 순열 AUC N-P 0.97 · N-R 1.00)"),
  stringsAsFactors = FALSE)
tryCatch(write_xlsx(list(
  Audit   = ALIGN_AUDIT,
  Samples = base_combined_meta[!is.na(base_combined_meta$Align_Role),
                               intersect(c("Sample", "PatientID", "Cohort_ID", "Batch", "Group", "Align_Role", "Split"),
                                         colnames(base_combined_meta)), drop = FALSE],
  Method  = ALIGN_METHOD),
  file.path(data_dir, "ALIGN_Anchor_Audit.xlsx")),
  error = function(e) message("   !! [ALIGN-P] 감사표 저장 실패: ", e$message))

# ── 분산 0 제거는 TRAIN 기준으로 ──
train_idx  <- which(base_combined_meta$Split == "train")
train_meta <- base_combined_meta[train_idx, ]
train_expr <- base_combined_expr[, train_idx, drop = FALSE]

gene_vars <- apply(train_expr, 1, var, na.rm = TRUE)
zero_var_genes <- names(gene_vars[gene_vars == 0 | is.na(gene_vars)])
if (length(zero_var_genes) > 0) {
  message(sprintf("   -> TRAIN 분산 0 유전자 %d개 제거", length(zero_var_genes)))
  base_combined_expr <- base_combined_expr[!rownames(base_combined_expr) %in% zero_var_genes, ]
  train_expr         <- train_expr[!rownames(train_expr) %in% zero_var_genes, ]
}

# ══════════════════════════════════════════════════════════════════════════
# [P-18] 코호트 인벤토리 — PRD §9의 S1_cohort_inventory
# ══════════════════════════════════════════════════════════════════════════
cohort_inventory <- base_combined_meta %>%
  dplyr::count(Cohort_ID, Split, Group, name = "N") %>%
  dplyr::left_join(
    do.call(rbind, lapply(names(all_cohort_list), function(nm) {
      e <- all_cohort_list[[nm]]$expr
      data.frame(Cohort_ID = nm, N_gene = nrow(e),
                 Mean = round(mean(e, na.rm = TRUE), 3),
                 Max  = round(max(e,  na.rm = TRUE), 2),
                 Pct_zero = round(100 * mean(e == 0, na.rm = TRUE), 1),
                 stringsAsFactors = FALSE)
    })), by = "Cohort_ID") %>%
  dplyr::mutate(Cancer = COHORT_PLAN$cancer,
                Track  = COHORT_PLAN$track %||% "N-R") %>%   # [FIX] NULL 방어
  dplyr::select(Cancer, Track, Cohort_ID, Split, Group, N, N_gene, Mean, Max, Pct_zero)

print(cohort_inventory)
write_xlsx(cohort_inventory, file.path(data_dir, "S1_cohort_inventory.xlsx"))

.rng <- range(cohort_inventory$Max, na.rm = TRUE)
if (diff(.rng) > 10)
  warning(sprintf("⚠️ [P-18] 코호트 간 발현 최대값 편차 큼 (%.1f ~ %.1f). 정량 파이프라인 확인",
                  .rng[1], .rng[2]))

# ══════════════════════════════════════════════════════════════════════════
# [P-16] TRAIN 전용 보정 — [ALIGN-P 261031r] 주 분석 = 원발 기준 정렬 (P-16b) · ComBat 은 mod = NULL 민감도 판(4.11 B)에만 남는다
# 기존: test 코호트가 배치 보정 파라미터 추정에 참여 → 누수
# 변경: ComBat은 TRAIN에서만 적합. test/observe는 raw 동결.
# 통합형 규약: "ComBat / DEG / Cox / 궤적 / ML / BPWV 전부 train 에서만 적합"
# ══════════════════════════════════════════════════════════════════════════
library(sva)

# ── [P-16-pre] CGGA 계열 배치 병합 ──
#  CGGA_Normal_20은 Normal만 보유하므로 병합 없이는 rank 검증에서 반드시 실패한다.
#  셋 모두 RSEM 동일 플랫폼이므로 통합형도 이 병합을 채택했다.
CGGA_MERGE_MAP <- c("CGGA325" = "CGGA", "CGGA693" = "CGGA", "CGGA_Normal_20" = "CGGA")
train_meta$Batch <- ifelse(train_meta$Batch %in% names(CGGA_MERGE_MAP),
                           CGGA_MERGE_MAP[train_meta$Batch], train_meta$Batch)
message("   [P-16-pre] CGGA 계열 배치 병합 — ComBat이 배치 인공물과 Normal 생물신호를 분리 가능")

# ── [P-16a] Group × Batch 교란 검사 ──
#  ComBat이 실제로 푸는 것은 [Batch dummies | Group dummies] 설계행렬이다.
#  어떤 배치가 특정 Group만 갖고 있으면 rank가 떨어져 보정이 붕괴한다.
message("\n--- [P-16a] ComBat 설계행렬 검증 ---")
print(table(train_meta$Batch, train_meta$Group))

.design_cb <- cbind(
  model.matrix(~ as.factor(train_meta$Batch)),
  model.matrix(~ as.factor(train_meta$Group))[, -1, drop = FALSE]
)
.rank_cb <- qr(.design_cb)$rank
message(sprintf("   [ComBat design] rank = %d / ncol = %d", .rank_cb, ncol(.design_cb)))

if (.rank_cb < ncol(.design_cb))   # [ALIGN-P 261031r] 주 분석은 군 라벨을 쓰지 않는 원발 기준 정렬이라 중단하지 않고 기록만 한다
  message(sprintf("   [P-16a · 참고] Group × Batch 설계 rank %d < %d — 구 ComBat(mod = ~Group) 이면 중단됐을 설계. 주 분석(원발 기준 정렬)과 4.11 B(ComBat mod = NULL)는 이 설계를 쓰지 않는다",
                  .rank_cb, ncol(.design_cb)))

# ── [P-16b · ALIGN-P 261031r] 원발 기준 정렬 (구: ComBat mod = ~Group — 라벨 주입) ──
#   코호트 c · 유전자 g:  x' = (x − 기준평균_cg) × (통합기준SD_g / 기준SD_cg) + 전체기준평균_g
#   · 기준 = 그 코호트의 기준 원발만 (다른 코호트 · 분석 표본 · 군 라벨을 쓰지 않는다)
#   · 통합기준SD(코호트 안 분산의 자유도 가중 평균) · 전체기준평균(기준 수 가중)은 모든 코호트에 같은 유전자별 상수
#     → log2 척도가 유지된다 (DEG |logFC| > 1 기준 · 2차 F24 분모 그대로)
#   · 기준SD 하한 = 통합기준SD × ALIGN_MIN_SD_RATIO (거의 상수인 유전자가 한 코호트에서만 크게 불어나는 것 방지)
align_to_anchor <- function(E, M, cols, coh_col = "Cohort_ID", min_sd_ratio = ALIGN_MIN_SD_RATIO) {
  M   <- as.data.frame(M, stringsAsFactors = FALSE)
  smp <- as.character(M$Sample)
  coh <- stats::setNames(as.character(M[[coh_col]]), smp)
  E   <- as.matrix(E)
  anc  <- intersect(smp[M$Align_Role %in% "anchor"], colnames(E))
  cols <- intersect(cols, colnames(E))
  cc   <- sort(unique(coh[cols]))
  miss <- setdiff(cc, unique(coh[anc]))
  if (length(miss)) stop("[ALIGN-P] 기준 원발이 없는 코호트에 분석 표본이 있다: ", paste(miss, collapse = ", "))
  cc   <- sort(unique(c(cc, coh[anc])))                 # 기준만 있는 코호트(예: P-R 의 원발 전부가 기준인 코호트)도 통합값에 넣는다
  G    <- nrow(E)
  mu   <- matrix(NA_real_, G, length(cc), dimnames = list(rownames(E), cc)); vr <- mu
  nA   <- stats::setNames(integer(length(cc)), cc)
  for (k in seq_along(cc)) {
    X <- E[, anc[coh[anc] == cc[k]], drop = FALSE]
    nA[k] <- ncol(X); mu[, k] <- rowMeans(X)
    vr[, k] <- if (ncol(X) > 1) rowSums((X - mu[, k])^2) / (ncol(X) - 1) else 0
  }
  df      <- pmax(nA - 1L, 0L)
  s_pool  <- sqrt(as.numeric(vr %*% df) / sum(df))
  m_grand <- as.numeric(mu %*% nA) / sum(nA)
  fac <- matrix(1, G, length(cc), dimnames = dimnames(mu))
  for (k in seq_along(cc)) {
    s_c <- pmax(sqrt(vr[, k]), min_sd_ratio * s_pool)
    fac[, k] <- ifelse(is.finite(s_c) & s_c > 1e-8 & s_pool > 1e-8, s_pool / s_c, 1)
  }
  tf <- function(j) {
    out <- E[, j, drop = FALSE]
    for (k in seq_along(cc)) {
      jj <- j[coh[j] == cc[k]]
      if (length(jj)) out[, jj] <- (E[, jj, drop = FALSE] - mu[, k]) * fac[, k] + m_grand
    }
    out
  }
  out <- tf(cols)
  attr(out, "anchor_aligned") <- tf(anc)
  attr(out, "align_params") <- data.frame(
    Cohort_ID          = cc,
    N_anchor           = as.integer(nA),
    N_aligned_train    = vapply(cc, function(c) sum(coh[cols] == c), 0L),
    Median_abs_shift   = round(apply(abs(mu - m_grand), 2, stats::median), 4),   # 코호트 기준평균 − 전체기준평균 (log2)
    Median_scale       = round(apply(fac, 2, stats::median), 4),
    Pct_scale_capped   = round(100 * colMeans(fac >= 1 / min_sd_ratio - 1e-9), 2),
    stringsAsFactors = FALSE, row.names = NULL)
  out
}
message("-> [ALIGN-P] TRAIN 코호트를 기준 원발로 정렬 중 (군 라벨 미사용)...")
combat_expr <- align_to_anchor(base_combined_expr, base_combined_meta, colnames(train_expr))   # 변수 이름은 하류 호환을 위해 유지
ALIGN_PARAMS <- attr(combat_expr, "align_params"); .anchor_expr_aligned <- attr(combat_expr, "anchor_aligned")
attr(combat_expr, "align_params") <- NULL; attr(combat_expr, "anchor_aligned") <- NULL
combat_expr[is.na(combat_expr)] <- 0
print(ALIGN_PARAMS)
tryCatch(write_xlsx(list(Audit = ALIGN_AUDIT, Params = ALIGN_PARAMS,
                         Samples = base_combined_meta[!is.na(base_combined_meta$Align_Role),
                                                      intersect(c("Sample", "PatientID", "Cohort_ID", "Batch", "Group", "Align_Role", "Split"),
                                                                colnames(base_combined_meta)), drop = FALSE],
                         Method = ALIGN_METHOD),
                    file.path(data_dir, "ALIGN_Anchor_Audit.xlsx")),
         error = function(e) message("   !! [ALIGN-P] 감사표 저장 실패: ", e$message))

# [SENS-COMBAT · 261031r] 4.11 B 민감도 전용 — 같은 TRAIN 분석 표본 · CGGA 병합 배치의 ComBat(mod = NULL, 라벨 미사용)
#   주 분석(DEG · ML · 2차)은 원발 기준 정렬 행렬(P-16b)을 쓴다. 이 판은 다른 보정 방식에서도 결과가 서는지 보는 데만 쓴다.
combat_expr_nomod <- tryCatch({
  .cb0 <- ComBat(dat = as.matrix(train_expr), batch = train_meta$Batch, mod = NULL, par.prior = TRUE)
  .cb0[is.na(.cb0)] <- 0
  .cb0
}, error = function(e) { message("   !! [SENS-COMBAT] Group 공변량 없는 ComBat 실패: ", e$message); NULL })

# TRAIN은 보정본, 나머지는 raw 동결
base_corrected_expr <- base_combined_expr
base_corrected_expr[rownames(combat_expr), colnames(combat_expr)] <- combat_expr
if (!is.null(get0(".anchor_expr_aligned")))   # [ALIGN-P 261031r] 보정 전후 그림에서 기준 원발도 정렬된 값으로 (TRAIN 에는 들어가지 않는다)
  base_corrected_expr[rownames(.anchor_expr_aligned), colnames(.anchor_expr_aligned)] <- .anchor_expr_aligned
base_corrected_expr[is.na(base_corrected_expr)] <- 0

.n_anc_al <- if (is.null(get0(".anchor_expr_aligned"))) 0L else ncol(.anchor_expr_aligned)
message(sprintf("✅ [P-16 · ALIGN-P] TRAIN %d샘플 원발 기준 정렬 완료 · 기준 원발 %d샘플은 정렬에만 (TRAIN 아님) · 나머지 %d샘플 raw 동결.",
                ncol(combat_expr), .n_anc_al, ncol(base_corrected_expr) - ncol(combat_expr) - .n_anc_al))



# 5. 시각화 및 결과 저장
if(!requireNamespace("gridExtra", quietly = TRUE)) install.packages("gridExtra")
library(gridExtra)

message("-> 배치 보정 전후 비교 Plot 생성 중...")
plots_before <- draw_pca_box(as.matrix(base_combined_expr), base_combined_meta, "Base Before")
plots_after  <- draw_pca_box(as.matrix(base_corrected_expr), base_combined_meta, "Base After")

p_final <- grid.arrange(plots_before$box, plots_after$box, 
                        plots_before$pca, plots_after$pca, 
                        ncol=2, nrow=2)

ggsave(file.path(data_dir, "Batch_Correction_Comparison.png"), p_final, width=12, height=10)
message("✅ 배치 보정 비교 이미지 저장 완료: Batch_Correction_Comparison.png")

# =======================================================================================
# [Part 1-F] 통합 데이터 저장 (TCGA+CGGA 전수 Training 및 External 분리)
# =======================================================================================
message("\n--- 7. 데이터 전수 정규화 및 독립/통합 이중 저장 시작 ---")

# 메타데이터 정리 함수 (Sample 컬럼 중복 방지 및 ID 일치)
clean_meta_for_save <- function(df) {
  if(!"Sample" %in% colnames(df)) {
    df <- df %>% rownames_to_column("Sample")
  }
  rownames(df) <- df$Sample
  return(df)
}

# 1. [FIX-TRAINONLY] 외부 검증 데이터 혼입 원천 차단 (오직 Split == "train"만 편입)
train_meta    <- clean_meta_for_save(base_combined_meta[base_combined_meta$Split == "train", , drop = FALSE])
train_expr    <- base_corrected_expr[, train_meta$Sample, drop = FALSE]
stopifnot("[FIX-TRAINONLY] TRAIN 세트에 test/observe 혼입 발생" = all(train_meta$Split == "train"))

# 2. INTERNAL은 다운스트림 에러 방지용으로 빈 구조(Dummy)로 저장
internal_meta <- clean_meta_for_save(base_combined_meta[0, ])
internal_expr <- base_corrected_expr[, integer(0), drop=FALSE]

# =======================================================================================
# [수정] 통합 데이터 저장 (하위 호환용 EXTERNAL 유지 + 개별 독립 GSE 이중 저장)
# =======================================================================================
message("\n--- 7. 데이터 전수 정규화 및 독립/통합 이중 저장 시작 ---")

# 메타데이터 정리 함수 (Sample 컬럼 중복 방지 및 ID 일치)
clean_meta_for_save <- function(df) {
  if(!"Sample" %in% colnames(df)) {
    df <- df %>% rownames_to_column("Sample")
  }
  rownames(df) <- df$Sample
  return(df)
}

# 1. [FIX-TRAINONLY] 외부 검증 데이터 혼입 원천 차단 (오직 Split == "train"만 편입)
train_meta    <- clean_meta_for_save(base_combined_meta[base_combined_meta$Split == "train", , drop = FALSE])
train_expr    <- base_corrected_expr[, train_meta$Sample, drop = FALSE]
stopifnot("[FIX-TRAINONLY] TRAIN 세트에 test/observe 혼입 발생" = all(train_meta$Split == "train"))

# 2. INTERNAL은 다운스트림 에러 방지용으로 빈 구조(Dummy)로 저장
internal_meta <- clean_meta_for_save(base_combined_meta[0, ])
internal_expr <- base_corrected_expr[, integer(0), drop=FALSE]

# 3. [이중 저장 핵심] 외부 데이터 (GEO) 개별 독립 Z-score 정규화 및 개별 저장
message("-> External Cohort 개별 독립 Z-score 정규화 및 개별 rds 저장 중...")
base_genes <- rownames(base_corrected_expr)

ext_cohort_names <- setdiff(names(all_cohort_list), COHORT_PLAN$train)
ext_cohort_list <- all_cohort_list[ext_cohort_names]

# (A) 먼저 개별 rds 파일로 분리 저장
for(cohort_name in names(ext_cohort_list)) {
  d <- ext_cohort_list[[cohort_name]]
  
  common <- intersect(rownames(d$expr), base_genes)
  mat <- matrix(0, nrow=length(base_genes), ncol=ncol(d$expr), dimnames=list(base_genes, colnames(d$expr)))
  mat[common, ] <- d$expr[common, ]
  
  # 각 외부 코호트 독립 Z-score 변환 적용
  scaled_mat <- t(scale(t(mat)))
  scaled_mat[is.na(scaled_mat)] <- 0
  
  df_meta <- d$meta
  if(!"Sample" %in% colnames(df_meta)) df_meta <- df_meta %>% rownames_to_column("Sample")
  num_cols <- c("OS_Time", "OS_Status", "RFS_Time", "RFS_Status", "DES_Time", "DES_Status", "Age")
  for(col in num_cols) {
    if(col %in% colnames(df_meta)) df_meta[[col]] <- as.numeric(as.character(df_meta[[col]]))
  }
  df_meta <- df_meta %>% dplyr::select(Sample, Group, any_of(num_cols), Batch,
                                       any_of(c("Cohort_ID", "PatientID", "TumorID", "Tissue", "IDH")))   # [EVAL-UNIT]
  
  # 파일명 매칭 (예: Combined_Expr_GSE119834.rds)
  cohort_id <- toupper(gsub("geo", "GSE", cohort_name))
  
  saveRDS(scaled_mat, file.path(data_dir, paste0("Combined_Expr_", cohort_id, ".rds")))
  saveRDS(df_meta, file.path(data_dir, paste0("Combined_Meta_", cohort_id, ".rds")))
  # [EXT-NORM] frozen_z · hybrid_z 산출용 raw log2(TPM+1) — ComBat 미적용·동결. ★결측은 NA (0 아님)★
  raw_mat <- matrix(NA_real_, nrow = length(base_genes), ncol = ncol(d$expr),
                    dimnames = list(base_genes, colnames(d$expr)))
  raw_mat[common, ] <- d$expr[common, ]
  saveRDS(raw_mat, file.path(data_dir, paste0("Combined_ExprRAW_", cohort_id, ".rds")))
  message(sprintf("   ✓ 개별 저장 완료: %s", cohort_id))
}

# (B) 하위 호환성 유지를 위한 통합 Combined_Expr_EXTERNAL.rds 보존 작업
ext_expr_list <- lapply(ext_cohort_list, function(d) {
  common <- intersect(rownames(d$expr), base_genes)
  mat <- matrix(0, nrow=length(base_genes), ncol=ncol(d$expr), dimnames=list(base_genes, colnames(d$expr)))
  mat[common, ] <- d$expr[common, ]
  scaled_mat <- t(scale(t(mat)))
  scaled_mat[is.na(scaled_mat)] <- 0
  return(scaled_mat)
})
external_expr <- do.call(cbind, ext_expr_list)

ext_meta_list <- lapply(ext_cohort_list, function(d) {
  df <- d$meta
  if(!"Sample" %in% colnames(df)) df <- df %>% rownames_to_column("Sample")
  num_cols <- c("OS_Time", "OS_Status", "RFS_Time", "RFS_Status", "DES_Time", "DES_Status", "Age")
  for(col in num_cols) {
    if(col %in% colnames(df)) df[[col]] <- as.numeric(as.character(df[[col]]))
  }
  return(df %>% dplyr::select(Sample, Group, any_of(num_cols), Batch))
})
external_meta <- bind_rows(ext_meta_list)
rownames(external_meta) <- make.unique(external_meta$Sample)
external_expr <- external_expr[, external_meta$Sample]

# 4. RDS 파일 최종 일괄 저장
# ══════════════════════════════════════════════════════════════════════════
# [DB1·DB2] GBM 데이터베이스 — 통합형 DB1/DB2 이식
#   ★데이터베이스 확대 ≠ 학습 확대★ 학습·외부 구분 없이 로드된 전 코호트를 담는다.
#   ★원칙★ 값을 변형하지 않는다. log2(TPM+1) · ComBat 미적용 · 유전자 축만 맞춤.
#     교집합: 결측 없음 — 분석용 / 합집합: NA 보존 — 보존용 (0 으로 채우지 않는다)
#   GSE255626(CSPMI)은 이 단계 뒤에 로드되므로 여기 포함되지 않는다.
#   어레이(외부검증 2)는 척도가 달라 통합 행렬에 넣지 않는다 → 05_array_rankonly
# ══════════════════════════════════════════════════════════════════════════
DB_ROOT <- file.path(main_output_dir, "DB_Package")
DB_DIR  <- setNames(file.path(DB_ROOT, c("00_raw_by_cohort", "01_integrated", "02_layer_processed",
                                         "03_dictionary", "04_results", "05_array_rankonly")),
                    c("raw", "int", "lay", "dict", "res", "arr"))
invisible(lapply(DB_DIR, dir.create, recursive = TRUE, showWarnings = FALSE))
.db_save_expr <- function(mat, stem, dir) {
  saveRDS(mat, file.path(dir, paste0(stem, ".rds")))
  data.table::fwrite(data.table::data.table(Gene = rownames(mat), as.data.frame(mat, check.names = FALSE)),
                     file.path(dir, paste0(stem, ".csv.gz")))
}
# [DB-META] 표 = RDS + CSV(UTF-8 BOM, Excel 한글 호환) + XLSX(Data + README 시트)
#   XLSX 는 행 100,000 · 열 16,384 이하에서만 (Excel 한계 · 파일 크기)
#   발현 행렬은 CSV.gz + RDS 만 — 유전자 수 × 샘플 수가 XLSX 에서 실용 범위를 넘는다.
#     (CSV 를 Excel 로 열면 SEPT9 등이 날짜로 바뀌므로 발현은 R/Python 으로 읽을 것)
.db_save_tbl <- function(df, stem, dir, note = NULL, xlsx_row_cap = 100000) {
  df <- as.data.frame(df)
  saveRDS(df, file.path(dir, paste0(stem, ".rds")))
  data.table::fwrite(df, file.path(dir, paste0(stem, ".csv")), bom = TRUE)
  if (nrow(df) <= xlsx_row_cap && ncol(df) <= 16384) {
    .sh <- list(Data = df)
    if (!is.null(note)) .sh$README <- data.frame(Item = names(note), Detail = unlist(note), stringsAsFactors = FALSE)
    tryCatch(writexl::write_xlsx(.sh, file.path(dir, paste0(stem, ".xlsx"))),
             error = function(e) message("   !! xlsx 실패(", stem, "): ", e$message))
  }
  if (!is.null(note)) writeLines(paste0(names(note), ": ", unlist(note)),
                                 file.path(dir, paste0(stem, "_README.txt")))
}
.db_layer <- function(cid) if (cid %in% COHORT_PLAN$train) "L1_TRAIN" else
  if (cid %in% COHORT_PLAN$external1) "L3_EXTERNAL1" else "OTHER"
tryCatch({
  message("\n--- 📦 [DB1·DB2] GBM 데이터베이스 구축 ---")
  .pool <- lapply(names(all_cohort_list), function(nm) {
    d <- all_cohort_list[[nm]]; m <- as.data.frame(d$meta)
    if (!"Sample" %in% names(m)) m <- tibble::rownames_to_column(m, "Sample")
    m$Source   <- nm
    m$Layer_DB <- .db_layer(nm)
    m$Axis     <- if (nm %in% COHORT_PLAN$train) "TRAIN" else
      if (nm %in% names(COHORT_PLAN$external1_axis)) unname(COHORT_PLAN$external1_axis[nm]) else NA_character_
    list(expr = d$expr, meta = m)
  })
  names(.pool) <- names(all_cohort_list)
  for (nm in names(.pool)) {                       # DB1 — 코호트별 원자료 스냅샷
    .db_save_expr(.pool[[nm]]$expr, paste0("RAW_Expr_", nm), DB_DIR[["raw"]])
    .db_save_tbl(.pool[[nm]]$meta, paste0("RAW_Meta_", nm), DB_DIR[["raw"]])
  }
  .g_int <- Reduce(intersect, lapply(.pool, function(p) rownames(p$expr)))
  .g_uni <- Reduce(union,     lapply(.pool, function(p) rownames(p$expr)))
  .E_int <- do.call(cbind, lapply(.pool, function(p) p$expr[.g_int, , drop = FALSE]))
  .E_uni <- do.call(cbind, lapply(.pool, function(p) {
    m <- p$expr; miss <- setdiff(.g_uni, rownames(m))
    if (length(miss)) m <- rbind(m, matrix(NA_real_, length(miss), ncol(m), dimnames = list(miss, colnames(m))))
    m[.g_uni, , drop = FALSE] }))
  .M <- dplyr::bind_rows(lapply(.pool, function(p) p$meta))
  stopifnot("[DB2] 샘플 수 불일치" = ncol(.E_int) == nrow(.M))
  .db_save_expr(.E_int, "DB_Expr_ALLCOHORT_intersect_log2TPM", DB_DIR[["int"]])
  .db_save_expr(.E_uni, "DB_Expr_ALLCOHORT_union_log2TPM",     DB_DIR[["int"]])
  .db_save_tbl(.M, "DB_Meta_ALLCOHORT", DB_DIR[["int"]], note = list(
    Scope     = "로드된 전 RNA-seq 코호트 (학습 + 외부검증1)",
    Layer_DB  = "L1_TRAIN / L3_EXTERNAL1 (홀드아웃 폐지 — EXP-DB)",
    Axis      = "TRAIN / D1(N·P) / D2(P·R) / P_only",
    Scale     = "log2(TPM+1) 통일 (FIX-UNIT). ComBat 미적용",
    Metadata  = "harmonize_meta 적용 (Age=년 · OS_Time=일 · 원본 *_orig) — DB-META",
    Intersect = sprintf("%d 유전자 — 결측 없음. 분석용", length(.g_int)),
    Union     = sprintf("%d 유전자 — NA 존재. 보존용. 0 으로 채우지 않음", length(.g_uni))))
  .inv <- do.call(rbind, lapply(names(.pool), function(nm) data.frame(
    Cohort = nm, Layer_DB = .pool[[nm]]$meta$Layer_DB[1], Axis = .pool[[nm]]$meta$Axis[1],
    N_genes = nrow(.pool[[nm]]$expr), N_samples = ncol(.pool[[nm]]$expr),
    Groups = paste(names(table(.pool[[nm]]$meta$Group)), as.integer(table(.pool[[nm]]$meta$Group)),
                   sep = "=", collapse = " / "), stringsAsFactors = FALSE)))
  .db_save_tbl(.inv, "DB_Cohort_Inventory", DB_DIR[["int"]]); print(.inv)
  message(sprintf("   ✅ [DB2] %d 코호트 · %d 샘플 × (교집합 %d / 합집합 %d)",
                  length(.pool), ncol(.E_int), length(.g_int), length(.g_uni)))
  rm(.E_uni)
}, error = function(e) message("   !! [DB1·DB2] 실패: ", e$message))
# ══════════════════════════════════════════════════════════════════════════
# [DB0] 원천 메타데이터 보관 — 로더가 버린 열까지 전부
#   임상표 원본 파일 복사 + CSV/XLSX 변환 · GEO series_matrix 의 pData 전 열 추출
#   ★값을 변형하지 않는다★ 정규화본은 RAW_Meta_* (DB1) 에 있다.
# ══════════════════════════════════════════════════════════════════════════
tryCatch({
  .src_dir <- file.path(DB_DIR[["raw"]], "source_metadata")
  dir.create(.src_dir, showWarnings = FALSE, recursive = TRUE)
  .gv <- function(v) if (exists(v)) get(v) else NA_character_
  .src_tab <- list(
    tcga    = file.path(.gv("p_tcga"), c("clinical.tsv", "follow_up.tsv", "gdc_sample_sheet.all.tsv")),
    cgga325 = file.path(.gv("p_cgga325"), "CGGA.mRNAseq_325_clinical.20200506.txt"),
    cgga693 = file.path(.gv("p_cgga693"), "CGGA.mRNAseq_693_clinical.20200506.txt"),
    cptac3  = if (dir.exists(.gv("p_cptac3"))) list.files(.gv("p_cptac3"),
                "^(clinical\\.tsv|gdc_sample_sheet.*\\.tsv)$", recursive = TRUE, full.names = TRUE) else character(0))
  .src_geo <- list(
    geo263588 = file.path(.gv("p_geo263588"), "GSE263588_series_matrix.txt.gz"),
    geo121720 = file.path(.gv("p_geo121720"), "GSE121720_series_matrix.txt.gz"),
    geo119834 = file.path(.gv("p_geo119834"), "GSE119834_series_matrix.txt.gz"),
    geo301596 = file.path(.gv("p_geo301596"), "GSE301596_series_matrix.txt"),
    geo139533 = file.path(.gv("p_geo139533"), "GSE139533_series_matrix.txt.gz"),
    geo155434 = file.path(.gv("p_geo155434"), "GSE155434_series_matrix.txt.gz"))
  .inv <- list()
  for (k in names(.src_tab)) for (f in .src_tab[[k]]) {
    d <- file.path(.src_dir, k); dir.create(d, showWarnings = FALSE)
    if (!file.exists(f)) { .inv[[length(.inv) + 1]] <- data.frame(Cohort = k, Source = basename(f), Type = "clinical",
                                                                 Rows = NA, Cols = NA, Status = "파일 없음"); next }
    file.copy(f, d, overwrite = TRUE)
    tb <- tryCatch(data.table::fread(f, data.table = FALSE, colClasses = "character"), error = function(e) NULL)
    if (!is.null(tb)) .db_save_tbl(tb, paste0("SRC_", k, "_", sub("\\.[^.]+$", "", basename(f))), d)
    .inv[[length(.inv) + 1]] <- data.frame(Cohort = k, Source = basename(f), Type = "clinical",
                                           Rows = NROW(tb), Cols = NCOL(tb), Status = if (is.null(tb)) "복사만(파싱 실패)" else "복사+변환")
  }
  for (k in names(.src_geo)) {
    f <- .src_geo[[k]]; d <- file.path(.src_dir, k); dir.create(d, showWarnings = FALSE)
    if (!file.exists(f)) { .inv[[length(.inv) + 1]] <- data.frame(Cohort = k, Source = basename(f), Type = "GEO pData",
                                                                 Rows = NA, Cols = NA, Status = "파일 없음"); next }
    file.copy(f, d, overwrite = TRUE)
    pd <- tryCatch({ g <- GEOquery::getGEO(filename = f, GSEMatrix = TRUE, getGPL = FALSE)
                     if (inherits(g, "list")) g <- g[[1]]
                     tibble::rownames_to_column(as.data.frame(Biobase::pData(g)), "GSM") },
                   error = function(e) NULL)
    if (!is.null(pd)) .db_save_tbl(pd, paste0("SRC_", k, "_pData_full"), d)
    .inv[[length(.inv) + 1]] <- data.frame(Cohort = k, Source = basename(f), Type = "GEO pData",
                                           Rows = NROW(pd), Cols = NCOL(pd), Status = if (is.null(pd)) "복사만(파싱 실패)" else "복사+pData 전 열")
  }
  .inv <- dplyr::bind_rows(.inv); print(.inv)
  .db_save_tbl(.inv, "SRC_Metadata_Inventory", .src_dir, note = list(
    Purpose = "원천 메타데이터 보관 — 로더가 선택하지 않은 열까지 전부",
    Values  = "변형 없음 (모든 열 문자형으로 읽음). 정규화본은 00_raw_by_cohort/RAW_Meta_*",
    Missing = "cgga_norm 은 원천 임상표가 없다 (정상 뇌조직)"))
  message(sprintf("   ✅ [DB0] 원천 메타 %d건 → %s", sum(.inv$Status != "파일 없음"), .src_dir))
}, error = function(e) message("   !! [DB0] 실패: ", e$message))

# ── [DB-META] 사전(dictionary) — 정규화·단위·심볼 감사표와 컬럼 정의 ──
tryCatch({
  if (exists("HARMON_AUDIT_TBL")) .db_save_tbl(HARMON_AUDIT_TBL, "DICT_Metadata_Harmonization_Audit", DB_DIR[["dict"]])
  if (length(SCALE_AUDIT)) .db_save_tbl(dplyr::bind_rows(SCALE_AUDIT), "DICT_Expression_Scale_Audit", DB_DIR[["dict"]])
  if (exists("SYMBOL_AUDIT") && length(SYMBOL_AUDIT)) {
    .sa <- tryCatch(dplyr::bind_rows(lapply(SYMBOL_AUDIT, as.data.frame)), error = function(e) NULL)
    if (!is.null(.sa)) .db_save_tbl(.sa, "DICT_Gene_Symbol_Audit", DB_DIR[["dict"]])
  }
  .db_save_tbl(data.frame(
    Column = c("Sample", "Group", "Cohort_ID", "Batch", "PatientID", "TumorID", "Tissue",
               "Age", "Age_orig", "OS_Time", "OS_Time_orig", "OS_Status", "OS_days", "OS_months", "OS_event",
               "Has_Survival", "Has_Age", "Missing_Type", "Source", "Layer_DB", "Axis", "OS_Time_dx", "OS_Rec_Days", "OS_Rec_Source", "OS_Origin"),
    Definition = c("샘플 ID (GSM · TCGA barcode · CGGA ID 등)", "Normal / Primary / Recurrence",
                   "코호트 키 (소문자)", "원 배치명", "환자 ID (코호트 접두어 포함)", "종양 ID (다구역 코호트)",
                   "조직 유형", "진단 나이 — 년 (정규화·승격)", "원본 Age (TCGA·CPTAC 는 일 단위)",
                   "전체생존 — 일 (정규화·승격, 0 이하는 NA) · 시간 0 = 분석 표본을 얻은 시점 [OS-REC]", "원본 OS_Time", "사건 1=사망 0=중도절단",
                   "= OS_Time", "OS_Time / 30.44", "OS_Status 재판정 (참조용)",
                   "생존 분석 가능 여부", "나이 가용 여부",
                   "COMPLETE / STRUCTURAL(정상) / COHORT_LEVEL(DB 미제공) / SAMPLE_LEVEL(개별 누락)",
                   "DB 소스 코호트", "L1_TRAIN / L3_EXTERNAL1", "TRAIN / D1 / D2 / P_only",
                   "[OS-REC] 첫 진단 기준 원래 OS — 일 (TCGA·CPTAC)", "[OS-REC] 첫 재발(진행)일 — 일", "[OS-REC] 재발일을 가져온 GDC 열",
                   "[OS-REC] 시간 0 의 출처 (진단 · 재발 수술 · 재발일 · 생존 제외)"),
    stringsAsFactors = FALSE), "DICT_Column_Definitions", DB_DIR[["dict"]])
  message("   ✅ [DB-META] 사전 저장 → 03_dictionary")
}, error = function(e) message("   !! [DB-META] 사전 저장 실패: ", e$message))
saveRDS(train_expr,    file.path(data_dir, "Combined_Expr_TRAIN.rds"))
saveRDS(train_meta,    file.path(data_dir, "Combined_Meta_TRAIN.rds"))
# [ALIGN-P 261031r] 기준 원발 — 정렬에만 썼고 TRAIN 분석에는 없다 (감사 · 민감도용 보관 · 하류 단계는 읽지 않는다)
tryCatch({
  .am <- clean_meta_for_save(base_combined_meta[base_combined_meta$Split %in% "anchor", , drop = FALSE])
  saveRDS(.am, file.path(data_dir, "Combined_Meta_ANCHOR.rds"))
  if (!is.null(get0(".anchor_expr_aligned")) && nrow(.am))
    saveRDS(.anchor_expr_aligned[intersect(rownames(train_expr), rownames(.anchor_expr_aligned)),
                                 intersect(.am$Sample, colnames(.anchor_expr_aligned)), drop = FALSE],
            file.path(data_dir, "Combined_Expr_ANCHOR_aligned.rds"))
  message(sprintf("   [ALIGN-P] 기준 원발 %d샘플 따로 저장 (Combined_Meta_ANCHOR · Combined_Expr_ANCHOR_aligned) — 하류 분석 미사용", nrow(.am)))
}, error = function(e) message("   !! [ALIGN-P] 기준 원발 저장 실패: ", e$message))
saveRDS(internal_expr, file.path(data_dir, "Combined_Expr_INTERNAL.rds"))
saveRDS(internal_meta, file.path(data_dir, "Combined_Meta_INTERNAL.rds"))
saveRDS(external_expr, file.path(data_dir, "Combined_Expr_EXTERNAL.rds"))
saveRDS(external_meta, file.path(data_dir, "Combined_Meta_EXTERNAL.rds"))
if (!is.null(get0("combat_expr_nomod"))) {                      # [SENS-COMBAT] 민감도 분석 전용 저장본
  .cbn <- combat_expr_nomod[intersect(rownames(train_expr), rownames(combat_expr_nomod)),
                            intersect(colnames(train_expr), colnames(combat_expr_nomod)), drop = FALSE]
  saveRDS(.cbn, file.path(data_dir, "Combined_Expr_TRAIN_ComBatNoMod.rds"))
  message(sprintf("   [SENS-COMBAT] Group 공변량 없는 ComBat 판 저장 (민감도 분석 전용): %d 유전자 × %d 샘플",
                  nrow(.cbn), ncol(.cbn)))
  rm(.cbn)
}

# ══════════════════════════════════════════════════════════════════════════
# [FIX-3WAY] BPWV-R 의 3-way 컨텍스트 파일 생성
#
#  BPWV-R 19개 수식은 전부 (eN, eP, eR) 함수이며 2차 ML 블록에서
#  Combined_Expr_3WAY_FULL.rds / Combined_Meta_3WAY.rds 를 읽는다.
#  그런데 이 파일을 만드는 코드가 없어 stopifnot(has_3way) 에서 중단됐다.
#
#  TRAIN 이 이미 Normal / Primary / Recurrence 3-class 완비이므로 그대로 쓴다.
#  ★N-P 트랙에도 필요하다★ 1차 ML·Gatekeeper 는 N vs P 만 쓰지만,
#  2차 BPWV-R 은 d2 = R − P 계산을 위해 3-way 전체를 로드한다 (scope 비대칭).
# ══════════════════════════════════════════════════════════════════════════
saveRDS(train_expr, file.path(data_dir, "Combined_Expr_3WAY_FULL.rds"))
saveRDS(train_meta, file.path(data_dir, "Combined_Meta_3WAY.rds"))

.n3 <- table(train_meta$Group)
message(sprintf("✅ [FIX-3WAY] 3-way 컨텍스트 저장: %s",
                paste(names(.n3), as.integer(.n3), sep = "=", collapse = " / ")))
if (!"Recurrence" %in% names(.n3))
  warning("⚠️ [FIX-3WAY] Recurrence 없음 — BPWV-R 이 중단됩니다")



message("✅ [이중 저장 완료] 하위 호환용 EXTERNAL 및 3종의 개별 GSE 파일이 안전하게 생성되었습니다.")

# =======================================================================================
# [Pan-Cancer 준비] 정규화/단위통일 완료된 마스터 데이터베이스 TSV/CSV 물리적 추출
# =======================================================================================
message("\n--- 8. 마스터 데이터베이스 물리 파일 추출 (TSV/CSV) 시작 ---")

db_export_dir <- file.path(main_output_dir, "0_Harmonized_DB_Export")
dir.create(db_export_dir, showWarnings = FALSE)

# ══════════════════════════════════════════════════════════════════════════
# [FIX-EXPORT] 메타 저장 방어 함수
#   clean_meta_for_save() 와 ext_meta_list 생성부가 이미 Sample 컬럼을
#   만들어 두므로, rownames_to_column("Sample") 을 또 호출하면 중복된다.
#   어느 쪽이 들어와도 안전하도록 조건부로 처리한다.
# ══════════════════════════════════════════════════════════════════════════
.meta_out <- function(m) {
  m <- as.data.frame(m)
  if (!"Sample" %in% colnames(m)) m <- tibble::rownames_to_column(m, "Sample")
  m
}

# 1) Base Cohort (TRAIN) - ComBat 보정된 Log2 TPM+1 데이터
fwrite(as.data.frame(train_expr) %>% rownames_to_column("Gene_Symbol"),
       file.path(db_export_dir, "Harmonized_TRAIN_Expression.tsv"), sep="\t")
# [FIX-EXPORT] clean_meta_for_save() 가 이미 Sample 컬럼을 생성했다.
#   rownames_to_column("Sample") 을 또 호출하면 컬럼명이 중복된다.
fwrite(train_meta,
       file.path(db_export_dir, "Harmonized_TRAIN_Metadata.tsv"), sep="\t")

# 2) External Cohort (EXTERNAL) - Z-score 변환 및 통합된 외부 데이터
if(ncol(external_expr) > 0) {
  fwrite(as.data.frame(external_expr) %>% rownames_to_column("Gene_Symbol"),
         file.path(db_export_dir, "Harmonized_EXTERNAL_Expression.tsv"), sep="\t")
  fwrite(.meta_out(external_meta),
         file.path(db_export_dir, "Harmonized_EXTERNAL_Metadata.tsv"), sep="\t")
}

# 3) ALL-IN-ONE 메타데이터 병합본 (임상 분석/서드파티 툴 연동용 CSV)
all_meta_export <- bind_rows(
  train_meta %>% mutate(Dataset_Type = "TRAIN_Base"),
  external_meta %>% mutate(Dataset_Type = "EXTERNAL_Validation")
)
# [FIX-EXPORT] all_meta_export 는 bind_rows 산출물이라 행 이름이 무의미하다.
#   Sample 컬럼이 이미 있으므로 별도 행 이름 컬럼이 필요 없다.
fwrite(all_meta_export,
       file.path(db_export_dir, "Harmonized_ALL_Metadata_Combined.csv"))

message("✅ [DB Export 완료] 모든 전처리가 끝난 마스터 파일(TSV/CSV)이 추출되었습니다.")

# =========================================================================
# [2단계] 신규 외부 검증 코호트 명세 등록
# =========================================================================
EXTERNAL_COHORTS <- list(
  GSE255626 = list(
    name            = "GSE255626_RNAseq",
    expr_path       = "D:/GEO_Manual_Downloads/GSE255626_Processed_data_TPM_primary_GBM_20240210.xlsx",
    meta_path       = "D:/GEO_Manual_Downloads/GSE255626_series_matrix.txt.gz",
    platform        = "RNA-seq",
    data_type       = "TPM",
    is_log          = FALSE,
    id_type         = "Symbol",
    has_survival    = FALSE,      
    os_time_col     = NULL,   
    os_status_col   = NULL,
    target_meta_col = "title",
    group_rules     = list(
      Normal  = "cortex|tumor normal region|subventricular|corpus callosum|ventricle",
      # [정밀 패치] patient 뒤에 숫자만 오고 문자열이 끝나는($) 경우 또는 tumor core인 경우만 추출
      Primary = "tumor core region|patient [0-9]+$" 
    )
  )
)

# =========================================================================
# [2단계] 다중 외부 코호트 자동 로드, 표준화 및 K-NN 임상 데이터 전이 (CSPMI)
# =========================================================================
message("\n--- 🛡️ Starting Multi-Cohort Declarative Loader & Imputation Engine (CSPMI) ---")

impute_survival_by_knn <- function(ref_expr, ref_meta, target_expr, target_meta, k = 5) {
  common_genes <- intersect(rownames(ref_expr), rownames(target_expr))
  ref_vars <- apply(ref_expr[common_genes, ], 1, stats::var, na.rm = TRUE)
  top_genes <- names(sort(ref_vars, decreasing = TRUE))[1:min(2000, length(common_genes))]
  
  ref_sub <- ref_expr[top_genes, ]
  target_sub <- target_expr[top_genes, ]
  
  ref_samples_clean <- ref_meta %>% 
    filter(!is.na(OS_Time) & OS_Time > 0 & !is.na(OS_Status)) %>% 
    pull(Sample)
  ref_samples_clean <- intersect(ref_samples_clean, colnames(ref_sub))
  
  ref_mat <- as.matrix(ref_sub[, ref_samples_clean])
  target_mat <- as.matrix(target_sub)
  
  imputed_times <- numeric(ncol(target_mat))
  imputed_status <- numeric(ncol(target_mat))
  
  for (j in 1:ncol(target_mat)) {
    dists <- colSums((ref_mat - target_mat[, j])^2)
    nearest_indices <- order(dists)[1:k]
    nearest_samples <- names(dists)[nearest_indices]
    nearest_dists <- dists[nearest_indices]
    
    weights <- 1 / (nearest_dists + 1e-5)
    weights_norm <- weights / sum(weights)
    
    neighbor_times <- as.numeric(ref_meta[nearest_samples, "OS_Time"])
    imputed_times[j] <- sum(neighbor_times * weights_norm)
    
    neighbor_status <- as.numeric(ref_meta[nearest_samples, "OS_Status"])
    imputed_status[j] <- ifelse(sum(neighbor_status * weights_norm) >= 0.5, 1, 0)
  }
  
  target_meta_imputed <- target_meta
  target_meta_imputed$OS_Time <- imputed_times
  target_meta_imputed$OS_Status <- imputed_status
  target_meta_imputed$Is_Imputed_Clinical <- TRUE
  return(target_meta_imputed)
}

# 기존 통합 외부 3종 세트 보간 선행 가동
if (all(is.na(external_meta$OS_Time)) || sum(!is.na(external_meta$OS_Time)) < 5) {
  external_meta_imputed <- impute_survival_by_knn(train_expr, train_meta, external_expr, external_meta, k = 5)
  saveRDS(external_meta_imputed, file.path(data_dir, "Combined_Meta_EXTERNAL.rds"))
  message("   ✅ [CSPMI] Combined_Meta_EXTERNAL.rds (3-set) with imputed survival saved.")
}

# 신규 선언적 코호트 가동 및 개별 저장 (자가치료형 임상 컬럼 탐색기 통합 버전)
for(cohort_id in names(EXTERNAL_COHORTS)) {
  spec <- EXTERNAL_COHORTS[[cohort_id]]
  message(sprintf("\n   ▶ Standardizing cohort: %s ...", cohort_id))
  
  expr_path <- spec$expr_path
  if(!file.exists(expr_path)) {
    message(sprintf("   ⚠️ [Skip] File not found: %s", expr_path))
    next
  }
  
  # ==========================================
  # Step A. Expression 로드 (3-Way 지능형 파서 이식)
  # ==========================================
  ext <- tools::file_ext(expr_path)
  raw_expr <- tryCatch({
    if (ext == "rds") {
      readRDS(expr_path)
    } else if (ext %in% c("xls", "xlsx")) {
      library(readxl)
      as.data.frame(readxl::read_excel(expr_path))
    } else {
      # 3-Way 파훼법: 기호(!)로 시작하는 GEO 메타 텍스트를 감지하여 유연하게 건너뜀
      tmp <- suppressWarnings(data.table::fread(expr_path, fill = TRUE))
      if (nrow(tmp) > 0 && (any(grepl("^!", colnames(tmp))) || any(grepl("^!", tmp[[1]])))) {
        tmp <- suppressWarnings(data.table::fread(expr_path, skip = "ID_REF"))
        if (nrow(tmp) == 0) tmp <- suppressWarnings(data.table::fread(expr_path, skip = "Gene"))
        if (nrow(tmp) == 0) tmp <- suppressWarnings(data.table::fread(expr_path, skip = "!series_matrix_table_begin"))
      }
      as.data.frame(tmp)
    }
  }, error = function(e) {
    message("   !! Expr 로드 에러: ", e$message)
    NULL
  })
  
  if (is.null(raw_expr) || nrow(raw_expr) == 0) {
    message("   ⚠️ [Skip] Expression 데이터 로드 실패.")
    next
  }
  
  # !series_matrix_table_end 등 불필요한 메타데이터 하단 행 제거
  is_metadata_row <- grepl("^!", as.character(raw_expr[[1]]))
  if (any(is_metadata_row)) {
    raw_expr <- raw_expr[!is_metadata_row, ]
  }
  
  # 첫 번째 열을 유전자명으로 분리
  gene_names <- as.character(raw_expr[[1]])
  expr_mat_raw <- raw_expr[, -1, drop = FALSE]
  
  # 💡 [Ensembl ID 자동 치환 패치] Ensembl ID가 탐지되면 Symbol로 치환합니다.
  if (spec$id_type == "Ensembl") {
    message("   -> 🧬 Ensembl-to-Symbol mapping activated...")
    if (!requireNamespace("org.Hs.eg.db", quietly = TRUE)) {
      BiocManager::install("org.Hs.eg.db", update=FALSE, ask=FALSE)
    }
    library(org.Hs.eg.db)
    
    # 마침표 버전 번호 제거 (e.g. ENSG00000000003.10 -> ENSG00000000003)
    gene_names_clean <- gsub("\\..*$", "", gene_names)
    
    symbols <- tryCatch({
      AnnotationDbi::mapIds(org.Hs.eg.db, keys = gene_names_clean, column = "SYMBOL", keytype = "ENSEMBL", multiVals = "first")
    }, error = function(e) NULL)
    
    if (!is.null(symbols)) {
      valid_idx <- !is.na(symbols) & symbols != ""
      gene_names <- ifelse(valid_idx, symbols, gene_names)
      message(sprintf("      Successfully mapped %d / %d Ensembl genes to Symbols.", sum(valid_idx), length(gene_names)))
    }
  }
  
  # 텍스트형으로 굳어버린 샘플 열들을 강력한 수치형(Numeric) 매트릭스로 강제 재구축
  expr_mat <- matrix(as.numeric(as.matrix(expr_mat_raw)), nrow = nrow(expr_mat_raw), ncol = ncol(expr_mat_raw))
  rownames(expr_mat) <- make.unique(gene_names)
  colnames(expr_mat) <- colnames(expr_mat_raw)
  
  if(!spec$is_log && max(expr_mat, na.rm=TRUE) > 50) {
    expr_mat <- log2(expr_mat + 1)
  }
  
  # 독립 Z-score 변환 적용 [1, 2]
  expr_mat_scaled <- t(scale(t(expr_mat)))
  expr_mat_scaled[is.na(expr_mat_scaled)] <- 0
  
  # ==========================================
  # Step B. Metadata 로드 (GEO 원본 Meta 자동 감지 및 누락 방지 선언)
  # ==========================================
  meta_path <- spec$meta_path
  ext_meta <- tools::file_ext(meta_path)
  is_geo_matrix <- FALSE
  if (ext_meta %in% c("gz", "txt", "tsv")) {
    first_lines <- tryCatch(readLines(meta_path, n = 10), error=function(e) "")
    if (any(grepl("^!Series_|^!Sample_", first_lines))) is_geo_matrix <- TRUE
  }
  
  raw_meta <- tryCatch({
    if (cohort_id == "GSE121720") {
      message("   -> 💡 [GSE121720 Special] Direct Parsing GEO Series Matrix clinical features...")
      path_a <- spec$meta_path
      
      # 1. GEOquery를 이용하여 시리즈 메트릭스 파일에서 직접 pData 추출
      gse_obj <- GEOquery::getGEO(filename = path_a, GSEMatrix = TRUE, getGPL = FALSE)
      pdata_df <- as.data.frame(Biobase::pData(gse_obj))
      
      # 2. 샘플 고유 ID 식별자 및 타이틀 정제 ("AK002 [tumor RNA-seq]" -> "AK002")
      pdata_df$Sample_GSM <- rownames(pdata_df)
      pdata_df$Sample <- trimws(gsub("\\s*\\[.*\\].*", "", pdata_df$title))
      
      # 3. characteristics_ch1 열에 숨겨진 임상 정보 역추적 추출 헬퍼 (ignore.case 온점 정정 완료) [1]
      extract_char <- function(df, key_pattern) {
        char_cols <- grep("^characteristics_ch1", colnames(df), value = TRUE)
        result <- rep(NA, nrow(df))
        for(col in char_cols) {
          vals <- as.character(df[[col]])
          matches <- grepl(key_pattern, vals, ignore.case = TRUE)
          if(any(matches)) {
            parts <- strsplit(vals[matches], ":")
            extracted_vals <- sapply(parts, function(p) {
              if(length(p) >= 2) trimws(paste(p[-1], collapse = ":")) else NA
            })
            result[matches] <- extracted_vals
          }
        }
        return(result)
      }
      
      # 4. 임상 예후 변수 표준화 추출 및 동적 칼럼 생성 [1]
      os_months <- extract_char(pdata_df, "os \\(overall survival, month\\)")
      status_val <- extract_char(pdata_df, "survival_status")
      age_val <- extract_char(pdata_df, "age")
      
      pdata_df$OS_Time <- as.numeric(os_months) * 30.4 # 개월 -> 일 단위 정규화
      pdata_df$OS_Status <- ifelse(grepl("dead|deceased|1", status_val, ignore.case = TRUE), 1, 0)
      pdata_df$Age <- as.numeric(age_val)
      pdata_df$Group <- case_when(
        grepl("frontal|occipital|parietal|temporal|normal|cortex", pdata_df$Sample, ignore.case = TRUE) ~ "Normal",
        TRUE ~ "Primary"
      )
      
      # 5. 최종 가공된 데이터프레임 구조화 및 반환
      combined_meta <- pdata_df %>%
        dplyr::select(Sample, Group, OS_Time, OS_Status, Age)
      
      rownames(combined_meta) <- make.unique(as.character(combined_meta$Sample))
      combined_meta
    } else if (is_geo_matrix) {
      if (!requireNamespace("GEOquery", quietly = TRUE)) BiocManager::install("GEOquery", update = FALSE, ask = FALSE)
      as.data.frame(Biobase::pData(GEOquery::getGEO(filename = meta_path, GSEMatrix = TRUE, getGPL = FALSE)))
    } else if (ext_meta %in% c("xls", "xlsx")) {
      library(readxl)
      as.data.frame(readxl::read_excel(meta_path))
    } else if (ext_meta == "rds") {
      readRDS(meta_path)
    } else {
      suppressWarnings(as.data.frame(data.table::fread(meta_path, fill = TRUE)))
    }
  }, error = function(e) {
    message("   !! Meta 로드 실패: ", e$message)
    NULL
  })
  
  if (is.null(raw_meta) || nrow(raw_meta) == 0) {
    message("   ⚠️ [Skip] Metadata 데이터 로드 실패.")
    next
  }
  
  # ==========================================
  # Step C. GSM ID 안전 보존 조치 및 가드 선언
  # ==========================================
  if ("Sample" %in% colnames(raw_meta)) {
    meta_df <- as_tibble(raw_meta)
  } else {
    meta_df <- as_tibble(raw_meta, rownames = "Sample")
  }
  
  # 💡 [어댑터 1] GSE108474 (Rembrandt Special) 임상 ID ➡️ GSM ID 치환 엔진 (그룹 필터링 전에 실행하여 데이터 유실 차단) [2.3.2]
  if (cohort_id == "GSE108474" && "SUBJECT_ID" %in% colnames(meta_df)) {
    message("   -> 💡 [Rembrandt Special] Resolving GSM-to-Clinical ID mapping...")
    
    rembrandt_gse <- GEOquery::getGEO(filename = spec$expr_path, GSEMatrix = TRUE, getGPL = FALSE)
    rembrandt_pdata <- as.data.frame(Biobase::pData(rembrandt_gse))
    rembrandt_pdata$Sample_GSM <- rownames(rembrandt_pdata)
    rembrandt_pdata$Patient_ID <- gsub("[^0-9]", "", rembrandt_pdata$title)
    
    meta_df <- meta_df %>%
      mutate(Patient_ID = gsub("[^0-9]", "", as.character(SUBJECT_ID))) %>%
      inner_join(rembrandt_pdata %>% dplyr::select(Sample_GSM, Patient_ID), by = "Patient_ID") %>%
      mutate(Sample = Sample_GSM) # 가짜 인덱스를 진짜 GSM ID로 치환
  }
  
  sample_col <- intersect(c("Sample", "Sample_ID", "geo_accession", "ID"), colnames(meta_df))[1]
  if (is.na(sample_col)) {
    if ("Sample" %in% colnames(meta_df)) {
      sample_col <- "Sample"
    } else {
      meta_df$Sample <- rownames(raw_meta)
      sample_col <- "Sample"
    }
  } else {
    meta_df$Sample <- meta_df[[sample_col]]
  }
  
  # 💡 [Universal Group Classifier] 특정 한 개의 컬럼 대신 전체 열을 대상으로 그룹 키워드 전수조사 자동 분류 [2.3.2]
  group_vector <- apply(meta_df, 1, function(row) {
    row_str <- paste(as.character(row), collapse = " ")
    if (grepl("normal|cortex|control|tumor-free|non-tumor|subventricular|corpus callosum|ventricle", row_str, ignore.case = TRUE)) {
      return("Normal")
    } else if (grepl("recurr|relapse|second", row_str, ignore.case = TRUE)) {
      return("Recurrence")
    } else if (grepl("tumor|gbm|glioblastoma|primary|astrocytoma", row_str, ignore.case = TRUE)) {
      return("Primary")
    } else {
      return("Excluded")
    }
  })
  
  meta_df$Group <- group_vector
  meta_cleaned <- meta_df %>% filter(Group != "Excluded")
  
  # GSM ID 주변의 노이즈 및 R 접두사(X, .CEL, .1) 정규식 정제
  clean_sample_ids <- function(ids) {
    ids <- gsub('"', '', ids)
    ids <- trimws(ids)
    gsm_extracted <- stringr::str_extract(ids, "(?i)GSM[0-9]+")
    cleaned <- ifelse(!is.na(gsm_extracted), toupper(gsm_extracted), ids)
    cleaned <- gsub("(?i)\\.CEL$", "", cleaned)
    cleaned <- gsub("(?i)\\.gz$", "", cleaned)
    cleaned <- gsub("^X", "", cleaned)
    cleaned <- gsub("\\.1$", "", cleaned)
    return(cleaned)
  }
  
  colnames(expr_mat_scaled) <- clean_sample_ids(colnames(expr_mat_scaled))
  meta_cleaned$Sample <- clean_sample_ids(meta_cleaned$Sample)
  
  # -------------------------------------------------------------------------
  # 💡 [어댑터 2] GSE121720 / GSE255626 전체 컬럼 전수 스캔 역매핑 엔진 [2.3.2, 2.3.3]
  # -------------------------------------------------------------------------
  common_samples_test <- intersect(meta_cleaned$Sample, colnames(expr_mat_scaled))
  
  if (length(common_samples_test) == 0) {
    message("   -> 🔍 [Dynamic Mapping] GSM-to-Sample ID full-row scanning activated...")
    
    mapping_vector <- sapply(colnames(expr_mat_scaled), function(expr_id) {
      matches <- apply(meta_cleaned, 1, function(row) {
        any(grepl(expr_id, as.character(row), ignore.case = TRUE))
      })
      match_row <- which(matches)
      if (length(match_row) > 0) {
        return(meta_cleaned$Sample[match_row[1]]) 
      } else {
        return(NA)
      }
    })
    
    valid_mappings <- mapping_vector[!is.na(mapping_vector)]
    
    if (length(valid_mappings) > 0) {
      matched_expr_cols <- names(valid_mappings)
      expr_mat_scaled <- expr_mat_scaled[, matched_expr_cols, drop=FALSE]
      colnames(expr_mat_scaled) <- valid_mappings
      message(paste("   -> 🟢 [Dynamic Success] Matched", length(valid_mappings), "samples via full-row scan analysis!"))
    }
  }
  
  # -------------------------------------------------------------------------
  # 💡 [어댑터 3] GSE121720 전용 예후 변수 컬럼 매핑 보정
  # -------------------------------------------------------------------------
  if (cohort_id == "GSE121720") {
    time_col <- grep("os_month|overall_survival_month|months_survival", colnames(meta_cleaned), ignore.case = TRUE, value = TRUE)[1]
    status_col <- grep("survival_status|status|death|censor|event", colnames(meta_cleaned), ignore.case = TRUE, value = TRUE)[1]
    if(!is.na(time_col)) spec$os_time_col <- time_col
    if(!is.na(status_col)) spec$os_status_col <- status_col
  }
  
  # 공통 샘플 매칭
  common_samples <- intersect(meta_cleaned$Sample, colnames(expr_mat_scaled))
  message(paste("      - Final Verified Match Count :", length(common_samples)))
  
  if (length(common_samples) == 0) {
    message("   ⚠️ [Skip] 일치하는 공통 샘플이 없습니다.")
    next
  }
  
  expr_mat_scaled <- expr_mat_scaled[, common_samples, drop=FALSE]
  meta_cleaned <- meta_cleaned %>% filter(Sample %in% common_samples)
  
  if(spec$has_survival) {
    time_col <- spec$os_time_col
    status_col <- spec$os_status_col
    
    # 💡 [자가치료형 임상 컬럼 탐색기] 지정된 생존 임상 열이 누락된 경우, 전체 열에서 자동 탐색하여 자가 복구 [2.3.2]
    if (!status_col %in% colnames(meta_cleaned)) {
      status_col_detected <- grep("survival_status|status|death|censor|event|vital_status", colnames(meta_cleaned), ignore.case = TRUE, value = TRUE)[1]
      if (!is.na(status_col_detected)) status_col <- status_col_detected
    }
    if (!time_col %in% colnames(meta_cleaned)) {
      time_col_detected <- grep("survival|time|os|month|overall_survival_month", colnames(meta_cleaned), ignore.case = TRUE, value = TRUE)[1]
      if (!is.na(time_col_detected)) time_col <- time_col_detected
    }
    
    meta_final <- meta_cleaned %>%
      mutate(
        OS_Status = ifelse(str_detect(as.character(.[[status_col]]), "1|Dead|dead|DECEASED|True|true|DECEASED"), 1, 0),
        OS_Time = as.numeric(.[[time_col]]) * 30.4, # 개월 단위 -> 일 단위 표준화
        Is_Imputed_Clinical = FALSE
      )
  } else {
    meta_final <- impute_survival_by_knn(
      ref_expr = train_expr, 
      ref_meta = train_meta, 
      target_expr = expr_mat_scaled, 
      target_meta = meta_cleaned %>% mutate(OS_Time = NA, OS_Status = NA), 
      k = 5
    )
  }
  
  meta_final_save <- meta_final %>%
    mutate(Batch = cohort_id, Age = as.numeric(NA)) %>%
    dplyr::select(Sample, Group, OS_Time, OS_Status, Age, Batch, Is_Imputed_Clinical)
  
  saveRDS(expr_mat_scaled, file.path(data_dir, paste0("Combined_Expr_", cohort_id, ".rds")))
  saveRDS(meta_final_save, file.path(data_dir, paste0("Combined_Meta_", cohort_id, ".rds")))
}

# =========================================================================
# [2단계] 🔄 다중 외부 코호트 순차 루프 시작 선언문 (Train -> Test -> External -> New 4 Sets)
# =========================================================================
dataset_list <- c("TRAIN")

for (curr_set in dataset_list) 
  # 만약 특정 코호트 RDS가 미준비 상태면 스킵합니다.
  active_expr_path <- file.path(data_dir, paste0("Combined_Expr_", curr_set, ".rds"))
active_meta_path <- file.path(data_dir, paste0("Combined_Meta_", curr_set, ".rds"))
if(!file.exists(active_expr_path)) next

message(sprintf("\n\n========================================================"))
message(sprintf("▶▶ STARTING PIPELINE LOOP FOR DATASET: [ Combined_Expr_%s ]", curr_set))
message(sprintf("========================================================\n"))

track_name <- paste0("01_DEG_POOL_", curr_set)

# -----------------------------------------------------------------------
# ⚠️ 이 주석 아랫부분으로 기존의 모든 다운스트림 본문 코드들이 쭉 이어집니다.
# -----------------------------------------------------------------------


message("✅ [Part 1-F] 6개의 RDS 파일이 깨끗하게 재생성되었습니다.")
# 4. 데이터 분할 검증 PCA
message("-> 데이터 분할 확인용 PCA 생성 중...")
tryCatch({
  # [교정] 빈 매트릭스(internal_expr) 결합 시의 차원 리사이클링 오류 방지 [1.1.2]
  pca_df_list <- list(
    Train = data.frame(t(train_expr), Set="Train")
  )
  if(ncol(internal_expr) > 0) {
    pca_df_list$Internal <- data.frame(t(internal_expr), Set="Internal")
  }
  if(ncol(external_expr) > 0) {
    pca_df_list$External <- data.frame(t(external_expr), Set="External")
  }
  
  pca_df_all <- bind_rows(pca_df_list, .id = "DataSet")
  
  # 분산이 큰 Top 5000 유전자 추출 로직 (data.frame 변환 호환성 보장)
  top_var_genes <- names(sort(apply(train_expr, 1, stats::var), decreasing = TRUE))[1:min(5000, nrow(train_expr))]
  top_var_genes <- intersect(make.names(top_var_genes), colnames(pca_df_all)) 
  
  # PCA 수행 및 data.frame 명시적 구축
  pca_res <- prcomp(pca_df_all[, top_var_genes], scale. = TRUE)
  plot_df <- data.frame(DataSet = pca_df_all$DataSet, pca_res$x[, 1:2])
  
  p_pca <- ggplot(plot_df, aes(x=PC1, y=PC2, color=DataSet)) + 
    geom_point(alpha=0.5, size=2) + 
    theme_bw() + 
    labs(title="PCA Verification: Data Separation", 
         subtitle="Visualizing Train / Internal / External Sets") +
    theme(plot.title = element_text(face="bold", hjust=0.5))
  
  ggsave(file.path(data_dir, "PCA_Split_Verification.png"), p_pca, width=8, height=6, dpi=300)
  message("-> PCA 검증 플롯 저장 완료: PCA_Split_Verification.png")
}, error = function(e) message("!! PCA 검증 실패 (무시 가능): ", e$message))

message("\n✅ [Script 1 완료] 모든 데이터 처리가 성공적으로 종료되었습니다.")

# =======================================================================================
# [Part 1.5] Master Data Detailed Listing (v34.3 - 중복 방어 버전)
# =======================================================================================
message("\n--- 📊 [Script 1.5] Generating Master Data Detailed Listing ---")

if(!requireNamespace("writexl", quietly = TRUE)) install.packages("writexl")
library(writexl)

# 안전하게 병합하는 함수
safe_combine_meta <- function(df, label) {
  df <- df %>% mutate(DataSet = label)
  if(!"Sample" %in% colnames(df)) {
    df <- df %>% rownames_to_column("Sample")
  }
  return(as_tibble(df))
}

# [수정 지점] INTERNAL 병합 제거
all_meta <- bind_rows(
  safe_combine_meta(readRDS(file.path(data_dir, "Combined_Meta_TRAIN.rds")), "TRAIN"),
  safe_combine_meta(readRDS(file.path(data_dir, "Combined_Meta_EXTERNAL.rds")), "EXTERNAL")
)

# 엑셀 시트 구성
excel_export <- list()

excel_export[["01_Split_Summary"]] <- all_meta %>%
  group_by(DataSet, Group) %>%
  summarise(Count = n(), .groups = "drop") %>%
  pivot_wider(names_from = Group, values_from = Count, values_fill = 0)

excel_export[["02_Clinical_Details"]] <- all_meta %>%
  dplyr::select(Sample, DataSet, Batch, Group, any_of(c("Age", "OS_Time", "OS_Status", "RFS_Time", "DES_Time"))) %>%
  arrange(DataSet, Group)

message("-> 발현량 데이터 로드 중...")
excel_export[["03_Expr_TRAIN"]]    <- as.data.frame(readRDS(file.path(data_dir, "Combined_Expr_TRAIN.rds"))) %>% rownames_to_column("Gene")
# [수정 지점] 04_Expr_INTERNAL 로드 제거
excel_export[["05_Expr_EXTERNAL"]] <- as.data.frame(readRDS(file.path(data_dir, "Combined_Expr_EXTERNAL.rds"))) %>% rownames_to_column("Gene")

out_file <- file.path(data_dir, "00_Master_Data_Detailed_List_v34.xlsx")
write_xlsx(excel_export, out_file)


message("✅ [Success] 마스터 데이터 리포트 저장 완료!")

### ======================================================================================= ###
### Script 2: 탐색적 데이터 분석 (Discovery Phase) - v27.6 (DEG Pool Adaptive Edition)        ###
### [기능] DEG (Limma), WGCNA (LOCAL VAR), ML Feature Selection (Adaptive DEG Pool)          ###
### [v27.6 변경사항]                                                                          ###
###   1. 음수 절단 제거 (ComBat 보정 결과 보존)                                              ###
###   2. WGCNA LOCAL VAR 명시 (죽은 GLOBAL 분기 제거)                                        ###
###   3. Module 5 ML Feature Selection을 build_deg_pool_adaptive() 호출로 통일             ###
### ======================================================================================= ###

# --- 0. 라이브러리 로드 및 자동 설치 ---
message("--- [Script 2 v27.6] Loading Discovery Libraries & Installing Missing Packages ---")

suppressMessages({
  # 1. CRAN 패키지 자동 설치 확인
  cran_pkgs <- c("tidyverse", "data.table", "pheatmap", "viridis", "ggplot2", 
                 "ggrepel", "writexl", "grid", "RColorBrewer", "ggVennDiagram",
                 "xgboost", "caret", "randomForest", "glmnet", "e1071") 
  
  new_pkgs <- cran_pkgs[!(cran_pkgs %in% installed.packages()[,"Package"])]
  if(length(new_pkgs)) {
    message("Installing missing CRAN packages: ", paste(new_pkgs, collapse = ", "))
    install.packages(new_pkgs)
  }
  
  # 2. Bioconductor 패키지 설치 확인
  if (!requireNamespace("BiocManager", quietly = TRUE)) install.packages("BiocManager")
  
  bioc_pkgs <- c("limma", "sva", "NMF", "WGCNA", 
                 "clusterProfiler", "enrichplot", "org.Hs.eg.db", 
                 "DOSE", "ReactomePA", "pathview")
  
  for(p in bioc_pkgs) {
    if (!requireNamespace(p, quietly = TRUE)) {
      message(paste("Installing Bioconductor package:", p))
      BiocManager::install(p, update = FALSE, ask = FALSE)
    }
  }
  
  # 3. 라이브러리 로드
  library(tidyverse); library(data.table); library(limma)
  library(WGCNA); library(pheatmap); library(viridis); library(ggplot2)
  library(ggrepel); library(writexl); library(grid); library(RColorBrewer)
  library(ggVennDiagram)
  
  # ML Packages
  library(glmnet); library(caret); library(randomForest); library(xgboost)
  
  if(requireNamespace("NMF", quietly=TRUE)) library(NMF)
  
  # Enrichment Packages
  library(clusterProfiler); library(enrichplot); library(org.Hs.eg.db)
  library(DOSE); library(ReactomePA); library(pathview)
})

# WGCNA 멀티스레드 설정
allowWGCNAThreads()

# ============================================================================
# [SAFETY] DEG Pool Adaptive Function (Script 1 Master Standard에 없을 경우 자체 정의)
# ============================================================================
if(!exists("build_deg_pool_adaptive")) {
  message("--- [SAFETY] Master Standard not loaded. Defining build_deg_pool_adaptive() locally. ---")
  
  build_deg_pool_adaptive <- function(deg_res, 
                                      p_cutoff = 0.05, 
                                      logfc_cutoff = 1.0) {
    
    sig_deg <- deg_res %>% 
      filter(adj.P.Val < p_cutoff & abs(logFC) > logfc_cutoff & !is.na(logFC))
    
    n_up   <- sum(sig_deg$logFC > 0)
    n_down <- sum(sig_deg$logFC < 0)
    skew   <- ifelse(n_down > 0, n_up / n_down, NA)
    
    message("\n   === DEG Pool Build (natural distribution) ===")
    message(sprintf("   Cutoff      : adj.P<%.2f & |logFC|>%.1f", p_cutoff, logfc_cutoff))
    message(sprintf("   Total       : %d genes", nrow(sig_deg)))
    message(sprintf("   UP / DOWN   : %d / %d (skew=%.2f)", n_up, n_down, skew))
    message(sprintf("   No head limit applied — biological signal preserved\n"))
    
    return(list(
      pool_genes        = sig_deg$Gene,
      sig_deg_df        = sig_deg,
      n_total           = nrow(sig_deg),
      n_up              = n_up,
      n_down            = n_down,
      skew_ratio        = skew,
      p_cutoff_used     = p_cutoff,
      logfc_cutoff_used = logfc_cutoff
    ))
  }
}

# --- 1. 설정 및 데이터 로드 (v34.0 수정) ---
# [FIX-PATH] P-12 가 data_dir 에 암종 폴더를 추가했으므로 root_dir 도 맞춘다. #   Part 1 저장 경로: main_output_dir / COHORT_PLAN$cancer / 0_Base_Data 
root_dir <- "D:/Combined_Analysis_Results_v26_Normal-Recurrence DEG-ML(NR개량r)" 
data_dir <- file.path(root_dir, "0_Base_Data")

track_name <- if(exists("curr_set")) paste0("01_DEG_POOL_", curr_set) else "01_DEG_POOL"

if(!dir.exists(root_dir)) stop("!!! Root Directory not found. Run Script 1 first.")

# 메타데이터 로드: FULL → TRAIN
meta <- if(exists("curr_set")) readRDS(file.path(data_dir, paste0("Combined_Meta_", curr_set, ".rds"))) else readRDS(file.path(data_dir, "Combined_Meta_TRAIN.rds")) 

# [CRITICAL FIX] Expr 데이터 로드: FULL → TRAIN
expr <- if(exists("curr_set")) readRDS(file.path(data_dir, paste0("Combined_Expr_", curr_set, ".rds"))) else readRDS(file.path(data_dir, "Combined_Expr_TRAIN.rds"))

# 컬럼명 자동 보정
if(!"Sample" %in% colnames(meta)) {
  meta <- meta %>% rownames_to_column("Sample")
}

message("-> Script 1 Data Loaded Successfully.")

# --- 헬퍼 함수: 모든 플롯 자동 생성 ---
create_all_plots <- function(res, prefix, gene_fc, out_dir) {
  if(is.null(res) || nrow(res) == 0) return()
  
  # 1. ID 변환 (Entrez -> Symbol)
  tryCatch({
    res <- setReadable(res, OrgDb = org.Hs.eg.db, keyType = "ENTREZID")
  }, error = function(e) { }) 
  
  plot_dir <- file.path(out_dir, prefix)
  dir.create(plot_dir, showWarnings = FALSE)
  
  # 결과 엑셀 저장
  try({ write_xlsx(as.data.frame(res), file.path(plot_dir, paste0(prefix, "_Results.xlsx"))) }, silent=TRUE)
  
  n_show <- 20
  message(paste("   -> Drawing plots for:", prefix))
  
  # Plots
  tryCatch({ if(nrow(res)>0) ggsave(file.path(plot_dir, "1_Dotplot.png"), dotplot(res, showCategory=n_show), width=10, height=8) }, error=function(e) NULL)
  
  tryCatch({ 
    if(nrow(res)>0) {
      p_bar <- barplot(res, showCategory=n_show)
      ggsave(file.path(plot_dir, "2_Barplot.png"), p_bar, width=10, height=8)
    }
  }, error=function(e) NULL)
  
  tryCatch({
    if(nrow(res)>0) {
      p_cnet <- cnetplot(res, foldChange=gene_fc, showCategory=5, circular=FALSE, colorEdge=TRUE)  
      ggsave(file.path(plot_dir, "3_Cnetplot.png"), p_cnet, width=12, height=10)
    }
  }, error=function(e) {
    try({
      p_cnet_safe <- cnetplot(res, showCategory=5)
      ggsave(file.path(plot_dir, "3_Cnetplot_NoColor.png"), p_cnet_safe, width=12, height=10)
    }, silent=TRUE)
  })
  
  tryCatch({ if(nrow(res)>0) ggsave(file.path(plot_dir, "4_Heatplot.png"), heatplot(res, foldChange=gene_fc, showCategory=10), width=14, height=6) }, error=function(e) NULL)
  
  tryCatch({
    if(nrow(res)>=2) {
      res_sim <- pairwise_termsim(res)
      ggsave(file.path(plot_dir, "5_Emapplot.png"), emapplot(res_sim, showCategory=20), width=10, height=10)
    }
  }, error=function(e) NULL)
  
  if(inherits(res, "gseaResult") && nrow(res) > 0) {
    tryCatch({ ggsave(file.path(plot_dir, "6_Ridgeplot.png"), ridgeplot(res, showCategory=n_show), width=10, height=8) }, error=function(e) NULL)
  }
}


# --- 2. 메인 분석 ---

message(paste0("\n############################################################"))
message(paste0("### 🚀 Analyzing Track: ", track_name))
message(paste0("############################################################"))

res_dir <- file.path(root_dir, paste0("Result_", track_name))
dir.create(res_dir, showWarnings = FALSE)

# ============================================================================
# [CRITICAL FIX] 데이터 로드 + 결측치 보정 (음수 보존)
# ============================================================================
expr <- if(exists("curr_set")) readRDS(file.path(data_dir, paste0("Combined_Expr_", curr_set, ".rds"))) else readRDS(file.path(data_dir, "Combined_Expr_TRAIN.rds"))

# NA/Inf만 정리, 음수는 ComBat 보정 결과로서 보존
expr[!is.finite(expr)] <- 0
expr[is.na(expr)] <- 0
# ❌ 제거됨: if(min(expr) < 0) expr[expr < 0] <- 0
#   (음수는 ComBat 보정 결과의 자연스러운 산물. 강제 절단 시 DEG/WGCNA/ML 모두 왜곡)

# 음수 보존 진단
n_neg <- sum(expr < 0, na.rm = TRUE)
pct_neg <- 100 * n_neg / length(expr)
message(sprintf("-> Data Loaded: %d genes × %d samples", nrow(expr), ncol(expr)))
message(sprintf("   음수 값: %s개 (%.3f%%) — 보존됨 (Limma/WGCNA/ML 모두 안전)", 
                format(n_neg, big.mark=","), pct_neg))

# =========================================================================
# [Module 1] DEG Analysis (Limma) - 🚨 Recurrence 필터링 에러 수정판 🚨
# =========================================================================
message("\n-> [Module 1] DEG Analysis (Limma)...")
deg_dir <- file.path(res_dir, "1_DEG_Volcano")
dir.create(deg_dir, showWarnings = FALSE)

# 1. Normal과 Recurrence 그룹에 해당하는 샘플만 명시적으로 추출 (Primary 제외) [NR]
target_meta <- meta %>% filter(Group %in% c("Normal", "Recurrence"))
samples <- intersect(colnames(expr), target_meta$Sample)

# 2. 데이터 정렬 및 추출 (샘플 순서 완벽 동기화)
sub_expr <- expr[, samples, drop=FALSE]
sub_meta <- target_meta[match(samples, target_meta$Sample), ]

# 3. Design Matrix 생성 (이제 NA가 발생하지 않아 행/열 개수가 완벽히 일치함)
design <- model.matrix(~0 + factor(sub_meta$Group, levels=c("Normal","Recurrence")))
colnames(design) <- c("Normal", "Recurrence")

fit <- lmFit(sub_expr, design)
contrast <- makeContrasts(Recurrence - Normal, levels=design)
fit2 <- eBayes(contrasts.fit(fit, contrast))

deg_res <- topTable(fit2, number=Inf) %>% rownames_to_column("Gene") %>%
  mutate(Significance = case_when(
    adj.P.Val < 0.05 & logFC > 1.0 ~ "Upregulated",
    adj.P.Val < 0.05 & logFC < -1.0 ~ "Downregulated",
    TRUE ~ "Not Significant"
  ))

assign("deg_results", deg_res, envir = .GlobalEnv)
fwrite(deg_res, file.path(deg_dir, "DEG_Results.tsv"), sep="\t")

# Volcano Plot & Heatmap
p_vol <- ggplot(deg_res, aes(x=logFC, y=-log10(adj.P.Val), color=Significance)) +
  geom_point(alpha=0.5, size=1.5) +
  scale_color_manual(values=c("Upregulated"="#E41A1C", "Downregulated"="#377EB8", "Not Significant"="grey")) +
  geom_vline(xintercept=c(-1, 1), linetype="dashed") +
  geom_hline(yintercept=-log10(0.05), linetype="dashed") +
  theme_bw() + labs(title=paste("Volcano Plot:", track_name))
ggsave(file.path(deg_dir, "Volcano_Plot.png"), p_vol, width=8, height=6)

top50_up <- deg_res %>% filter(Significance=="Upregulated") %>% arrange(desc(logFC)) %>% head(50) %>% pull(Gene)
top50_down <- deg_res %>% filter(Significance=="Downregulated") %>% arrange(logFC) %>% head(50) %>% pull(Gene)
if(length(c(top50_up, top50_down)) > 10) {
  pheatmap(sub_expr[c(top50_up, top50_down), ], scale="row", show_colnames=FALSE, 
           cluster_cols=TRUE, cluster_rows=FALSE, 
           main="Top 100 DEGs", filename=file.path(deg_dir, "Heatmap_Top100.png"))
}

# =========================================================================
# [Module 3] NMF Clustering - SKIPPED (Handled by Script 6 Module B)
# =========================================================================
message("\n-> [Module 3] NMF Clustering: Skipped here (nrun=1 produces blank consensus map).")
message("   Full NMF with Rank Survey, Dual-Track, Annotations, and JPEG runs in Script 6 Module B.")

# =========================================================================
# [Module 4] WGCNA Network Analysis (LOCAL VAR Confirmed)
# =========================================================================
message("\n-> [Module 4] WGCNA Network Analysis (LOCAL VAR: Normal+Recurrence)...")
wgcna_dir <- file.path(res_dir, "4_WGCNA_Network")
dir.create(wgcna_dir, showWarnings = FALSE)

# ============================================================================
# [CRITICAL FIX] WGCNA Variance 기준 - LOCAL VAR 확정 (Normal+Primary)
# 죽은 GLOBAL 분기 제거 (track_name이 "01_DEG_POOL"이라 영원히 실행 안 됐던 코드)
# 메모리 갱신 필요: "Global VAR official" → "Local VAR (per-track Normal+Primary)"
# ============================================================================
w_vars <- apply(expr, 1, stats::var, na.rm=TRUE)
w_vars <- w_vars[!is.na(w_vars)]
n_genes <- min(3000, length(w_vars))
w_genes <- names(sort(w_vars, decreasing=T))[1:n_genes]

message(sprintf("   -> LOCAL VAR Top %d genes selected for WGCNA input.", length(w_genes)))

datExpr <- t(expr[w_genes, ])

powers <- c(1:10, seq(12,20,2))
sft <- pickSoftThreshold(datExpr, powerVector=powers, verbose=0)
# [FIX-B5] powerEstimate 는 부호 없는 R² 로 첫 통과 power 를 고른다 → 기울기 양수(비 scale-free)도 선택됨
.fi  <- sft$fitIndices
.sR2 <- -sign(.fi[, 3]) * .fi[, 2]
.okp <- which(.sR2 >= 0.85)
softPower <- if (length(.okp)) .fi[.okp[1], 1] else .fi[which.max(.sR2), 1]
message(sprintf("   [FIX-B5] soft power = %s (signed R² = %.3f%s · 구 powerEstimate = %s)", softPower,
                .sR2[match(softPower, .fi[, 1])], if (length(.okp)) "" else " — 0.85 미달, 최대값 사용",
                as.character(sft$powerEstimate)))

if (exists("cor", envir = .GlobalEnv)) temp_cor_func <- get("cor", envir = .GlobalEnv) else temp_cor_func <- stats::cor
assign("cor", WGCNA::cor, envir = .GlobalEnv)

tryCatch({
  net <- blockwiseModules(datExpr, power=softPower, TOMType="unsigned", minModuleSize=30,
                          reassignThreshold=0, mergeCutHeight=0.25, numericLabels=TRUE, 
                          pamRespectsDendro=FALSE, saveTOMs=FALSE, verbose=0, corType = "pearson")
  
  # Dendrogram
  pdf(file.path(wgcna_dir, "WGCNA_Dendrogram.pdf"), w=10, h=6)
  plotDendroAndColors(net$dendrograms[[1]], labels2colors(net$colors[net$blockGenes[[1]]]),
                      "Module Colors", dendroLabels=FALSE, hang=0.03, addGuide=TRUE)
  dev.off()
  
  # Module-Trait Heatmap
  moduleColors <- labels2colors(net$colors)
  MEs <- orderMEs(moduleEigengenes(datExpr, colors = moduleColors)$eigengenes)
  traits <- meta %>% filter(Sample %in% rownames(datExpr)) %>%
    mutate(Status_Code = ifelse(Group == "Recurrence", 1, 0)) %>%
    dplyr::select(Sample, Status_Code) %>% remove_rownames() %>% column_to_rownames("Sample")
  traits <- traits[rownames(datExpr), , drop=FALSE]
  
  moduleTraitCor <- stats::cor(MEs, traits, use = "p")
  moduleTraitPvalue <- corPvalueStudent(moduleTraitCor, nrow(datExpr))
  
  pdf(file.path(wgcna_dir, "WGCNA_Module_Trait_Heatmap.pdf"), width=8, height=10)
  labeledHeatmap(Matrix = moduleTraitCor, xLabels = "Pri vs Nor", yLabels = names(MEs), 
                 ySymbols = names(MEs), colorLabels = FALSE, colors = blueWhiteRed(50), 
                 textMatrix = paste(signif(moduleTraitCor, 2), "\n(", signif(moduleTraitPvalue, 1), ")", sep = ""), 
                 setStdMargins = FALSE, cex.text = 0.8, zlim = c(-1,1), main = "Module-Trait Relationships")
  dev.off()
  
  # Save Results
  geneTraitSignificance <- as.data.frame(stats::cor(datExpr, traits, use = "p"))
  names(geneTraitSignificance) <- paste("GS.", names(traits), sep="")
  geneModuleMembership <- as.data.frame(stats::cor(datExpr, MEs, use = "p"))
  names(geneModuleMembership) <- paste("MM", substring(names(MEs), 3), sep="") 
  geneInfo <- data.frame(Gene = colnames(datExpr), ModuleColor = moduleColors,
                         geneTraitSignificance, geneModuleMembership)
  
  if(!require("openxlsx")) install.packages("openxlsx")
  library(openxlsx)
  write.xlsx(geneInfo, file.path(wgcna_dir, "WGCNA_Full_Results.xlsx"))
  
  # Hub Gene Extraction
  top_module_me <- rownames(moduleTraitCor)[which.max(abs(moduleTraitCor[,1]))] 
  top_module_color <- substring(top_module_me, 3) 
  hub_genes_df <- geneInfo %>% filter(ModuleColor == top_module_color) %>%
    arrange(desc(abs(!!sym(paste0("MM", top_module_color)))))
  writeLines(head(hub_genes_df$Gene, 50), file.path(wgcna_dir, "WGCNA_Hub_Genes_TopModule.txt"))
  
}, error = function(e) message("   !! WGCNA Error: ", e$message), finally = {
  if(exists("temp_cor_func")) assign("cor", temp_cor_func, envir = .GlobalEnv)
})

# ==============================================================================
# [Add-on] Missing WGCNA Plots (A, D, E) - 변경 없음
# ==============================================================================

# 결과 저장 경로 설정
wgcna_dir <- file.path(root_dir, paste0("Result_", track_name), "4_WGCNA_Network")
dir.create(wgcna_dir, showWarnings = FALSE)

# [Image A] Soft Thresholding
message("-> [Image A] Generating Soft Thresholding Plots...")
if(exists("sft")) {
  pdf(file.path(wgcna_dir, "A_Soft_Thresholding_Plot.pdf"), width=9, height=5)
  par(mfrow = c(1, 2))
  cex1 = 0.9
  plot(sft$fitIndices[,1], -sign(sft$fitIndices[,3])*sft$fitIndices[,2],
       xlab="Soft Threshold (power)", ylab="Scale Free Topology Model Fit,signed R^2",
       type="n", main = paste("Scale independence"))
  text(sft$fitIndices[,1], -sign(sft$fitIndices[,3])*sft$fitIndices[,2],
       labels=powers, cex=cex1, col="red")
  abline(h=0.80, col="red")
  plot(sft$fitIndices[,1], sft$fitIndices[,5],
       xlab="Soft Threshold (power)", ylab="Mean Connectivity",
       type="n", main = paste("Mean connectivity"))
  text(sft$fitIndices[,1], sft$fitIndices[,5], labels=powers, cex=cex1, col="red")
  dev.off()
}

# [Image D] Gene Significance Barplot
message("-> [Image D] Generating Gene Significance Barplot...")
if(exists("geneTraitSignificance") && exists("moduleColors")) {
  gs_df <- data.frame(GS = abs(geneTraitSignificance[,1]), Module = moduleColors)
  plot_data <- gs_df %>% 
    dplyr::group_by(Module) %>% 
    dplyr::summarise(Mean_GS = mean(GS, na.rm=TRUE), SD_GS = sd(GS, na.rm=TRUE)/sqrt(dplyr::n())) %>%
    filter(Module != "grey")
  
  p_bar <- ggplot(plot_data, aes(x=Module, y=Mean_GS, fill=Module)) +
    geom_bar(stat="identity", color="black", width=0.7) +
    geom_errorbar(aes(ymin=Mean_GS, ymax=Mean_GS+SD_GS), width=0.2) +
    scale_fill_identity() + theme_bw() +
    labs(title="Gene Significance across Modules", y="Gene Significance (Abs)", x="Module") +
    theme(axis.text.x = element_text(angle=45, hjust=1))
  
  ggsave(file.path(wgcna_dir, "D_Gene_Significance_Barplot.pdf"), p_bar, width=8, height=6)
}

# [Image E] Venn Diagram
message("-> [Image E] Generating Venn Diagram (Top Module vs DEG)...")
if(exists("deg_res") && exists("moduleTraitCor")) {
  if(!requireNamespace("ggVennDiagram", quietly = TRUE)) install.packages("ggVennDiagram")
  library(ggVennDiagram); library(ggplot2); library(dplyr)
  
  deg_genes <- as.character(deg_res %>% filter(adj.P.Val < 0.05) %>% pull(Gene))
  
  if(exists("moduleTraitCor") && exists("datExpr") && exists("moduleColors")) {
    top_mod <- rownames(moduleTraitCor)[which.max(abs(moduleTraitCor[,1]))]
    top_color <- substring(top_mod, 3) 
    wgcna_genes <- as.character(colnames(datExpr)[moduleColors == top_color])
    
    if(length(deg_genes) == 0) deg_genes <- character(0)
    if(length(wgcna_genes) == 0) wgcna_genes <- character(0)
    
    venn_list <- list(WGCNA = wgcna_genes, DEG = deg_genes)
    
    tryCatch({
      p_venn <- ggVennDiagram(venn_list) + 
        scale_fill_gradient(low="white", high="purple") +
        labs(title=paste0("Overlap: Module(", top_color, ") vs DEG"))
      ggsave(file.path(wgcna_dir, "E_Venn_WGCNA_vs_DEG.pdf"), p_venn, width=7, height=6)
      message("✅ [Image E] Venn Diagram 저장 완료.")
    }, error = function(e) { })
  }
}

# =========================================================================
# [Module 5] ML Feature Selection (Adaptive DEG Pool - Script 5/10과 통일)
# =========================================================================
message("\n-> [Module 5] ML Feature Selection (Adaptive DEG Pool: natural distribution)...")

ml_out_dir <- file.path(res_dir, "7_ML_Feature_Selection") 
dir.create(ml_out_dir, showWarnings = FALSE)

if(exists("deg_res") && exists("expr") && exists("meta")) {
  
  # ============================================================================
  # [CRITICAL FIX] DEG Pool 통일 — build_deg_pool_adaptive() 호출
  # 기존: filter(adj.P.Val<0.05) →  [비대칭, |logFC|>1 누락]
  # 신규: adj.P.Val<0.05 & |logFC|>1 통과 전체 (자연 분포, head 리밋 없음)
  # ============================================================================
  pool_obj <- build_deg_pool_adaptive(deg_res, p_cutoff = 0.05, logfc_cutoff = 1.0)
  top_deg_genes <- pool_obj$pool_genes
  
  # 풀 구성 메타 정보 저장 (manuscript Methods용 reproducibility)
  pool_meta <- data.frame(
    Track             = track_name,
    P_Cutoff_Used     = pool_obj$p_cutoff_used,
    LogFC_Cutoff_Used = pool_obj$logfc_cutoff_used,
    N_Total           = pool_obj$n_total,
    N_UP              = pool_obj$n_up,
    N_DOWN            = pool_obj$n_down,
    Skew_Ratio        = pool_obj$skew_ratio,
    Head_Limit        = "None (natural distribution)",
    Build_Time        = as.character(Sys.time())
  )
  # ══════════════════════════════════════════════════════════════════════
  # [FIX-PATH] ml_out_dir 선행 보장
  #   L2803 의 정의가 res_dir → track_name 에 의존하는데, 실행 시점에
  #   비어 있으면 file.path() 가 character(0) 을 반환해 write_xlsx 가 거부한다.
  # ══════════════════════════════════════════════════════════════════════
  if (!exists("track_name") || length(track_name) != 1)
    track_name <- "01_DEG_POOL_TRAIN"
  if (!exists("res_dir") || length(res_dir) != 1)
    res_dir <- file.path(root_dir, paste0("Result_", track_name))
  if (!exists("ml_out_dir") || length(ml_out_dir) != 1)
    ml_out_dir <- file.path(res_dir, "7_ML_Feature_Selection")
  dir.create(ml_out_dir, recursive = TRUE, showWarnings = FALSE)
  
  write_xlsx(pool_meta, file.path(ml_out_dir, "00_DEG_Pool_Construction_Meta.xlsx"))
  message(sprintf("   -> ✅ DEG Pool meta saved: %d genes (UP=%d, DOWN=%d)",
                  pool_obj$n_total, pool_obj$n_up, pool_obj$n_down))
  
  # 분석 대상 샘플 필터링 (Normal vs Recurrence)
  target_samps <- meta %>% filter(Group %in% c("Normal", "Recurrence")) %>% pull(Sample)
  target_samps <- intersect(target_samps, colnames(expr))
  
  # 발현 매트릭스에서 해당 유전자만 추출
  valid_genes <- intersect(top_deg_genes, rownames(expr))
  
  ml_data <- t(expr[valid_genes, target_samps]) %>% 
    as.data.frame() %>% 
    rownames_to_column("Sample") %>% 
    left_join(meta %>% dplyr::select(Sample, Group), by="Sample") %>% 
    dplyr::select(-Sample) %>% 
    mutate(Group = factor(Group, levels = c("Normal", "Recurrence"))) %>% 
    na.omit()
  
  # 유전자 이름 안전화 (특수문자 처리)
  colnames(ml_data) <- make.names(colnames(ml_data))
  
  if(ncol(ml_data) > 5 && nrow(ml_data) > 10) {
    gene_sets <- list()
    
    # --- A. LASSO ---
    try({
      message("   ... Running LASSO Screening ...")
      x <- as.matrix(ml_data %>% dplyr::select(-Group))
      y <- ml_data$Group
      cv_lasso <- cv.glmnet(x, as.numeric(y)-1, family = "binomial", alpha = 1)
      l_genes <- rownames(coef(cv_lasso, s = "lambda.min"))[coef(cv_lasso, s = "lambda.min")[,1] != 0]
      gene_sets[["LASSO"]] <- l_genes[l_genes != "(Intercept)"]
    }, silent=TRUE)
    
    # --- B. Random Forest ---
    try({
      message("   ... Running Random Forest Importance ...")
      set.seed(123)
      rf_model <- randomForest(Group ~ ., data = ml_data, importance = TRUE, ntree = 300)
      rf_imp <- importance(rf_model)
      gene_sets[["Random_Forest"]] <- rownames(rf_imp)[order(rf_imp[,"MeanDecreaseGini"], decreasing = TRUE)][1:30]
    }, silent=TRUE)
    
    # --- C. XGBoost ---
    try({
      message("   ... Running XGBoost Ranking ...")
      data_x <- as.matrix(ml_data %>% dplyr::select(-Group))
      data_y <- as.numeric(ml_data$Group) - 1
      dtrain <- xgb.DMatrix(data = data_x, label = data_y)
      xgb_model <- xgb.train(params = list(objective="binary:logistic", eval_metric="logloss"), 
                             data=dtrain, nrounds=50, verbose=0)
      importance_matrix <- xgb.importance(model = xgb_model)
      gene_sets[["XGBoost"]] <- importance_matrix$Feature[1:min(30, nrow(importance_matrix))]
    }, silent=TRUE)
    
    # --- Intersection & Results Export ---
    if(length(gene_sets) > 0){
      p_venn_ml <- ggVennDiagram(gene_sets, label_alpha = 0) + 
        scale_fill_gradient(low = "#F4FAFE", high = "#4981BF") +
        labs(title = sprintf("ML Feature Selection (DEG Pool: %d genes, natural distribution)",
                             pool_obj$n_total))
      ggsave(file.path(ml_out_dir, "Venn_ML_Intersection.jpg"), p_venn_ml, width = 8, height = 8)
      
      intersection_genes <- Reduce(intersect, gene_sets)
      if(length(intersection_genes) > 0) {
        writeLines(intersection_genes, file.path(ml_out_dir, "Hub_Genes_Intersection_3Way.txt"))
        message("   -> ✅ 3-Way Hub Genes Saved.")
      } else {
        all_genes <- unlist(gene_sets)
        at_least_2 <- names(table(all_genes))[table(all_genes) >= 2]
        writeLines(at_least_2, file.path(ml_out_dir, "Hub_Genes_Intersection_2Way.txt"))
        message("   -> ✅ 2-Way Hub Genes Saved.")
      }
    }
  }
}


### ======================================================================================= ###
### [FIXED] Script 2 Patch: Detailed ML Gene List Export (변경 없음)                        ###
### ======================================================================================= ###

message(paste("\n--- [Script 2 Patch Fixed] Extracting Detailed Venn List for:", track_name, "---"))

if(!exists("gene_sets") || length(gene_sets) == 0) {
  ml_out_tmp <- file.path(root_dir, paste0("Result_", track_name), "7_ML_Feature_Selection")
  hub_file <- file.path(ml_out_tmp, "Hub_Genes_Intersection_3Way.txt")
  if(file.exists(hub_file)) {
    message("Warning: 'gene_sets' variable lost. Using saved Hub Genes for verification only.")
  } else {
    message("!!! 'gene_sets' variable is missing. Skipping Venn extraction for this track.")
  }
} else {
  
  ml_out_dir <- file.path(root_dir, paste0("Result_", track_name), "7_ML_Feature_Selection")
  dir.create(ml_out_dir, showWarnings = FALSE, recursive = TRUE) 
  
  # 영역별 유전자 추출 함수 (dplyr::select 명시)
  get_venn_partitions <- function(x) {
    all_genes <- unique(unlist(x))
    df_logic <- data.frame(Gene = all_genes)
    for(m in names(x)) {
      df_logic[[m]] <- df_logic$Gene %in% x[[m]]
    }
    df_logic$Region <- apply(df_logic[, -1], 1, function(row) {
      paste(names(row)[row], collapse = " & ")
    })
    return(df_logic)
  }
  
  # 리스트 생성 및 엑셀 저장
  message("-> Calculating Venn Partitions...")
  venn_df <- get_venn_partitions(gene_sets)
  
  region_stats <- venn_df %>% group_by(Region) %>% count() %>% arrange(desc(n))
  print(region_stats)
  
  excel_list <- list()
  excel_list[["00_Summary_Stats"]] <- region_stats
  excel_list[["01_Full_Matrix"]] <- venn_df
  
  regions <- unique(venn_df$Region)
  for(reg in regions) {
    sheet_name <- gsub(" & ", "_", reg)
    sheet_name <- stringr::str_trunc(sheet_name, 31, "right", ellipsis = "")
    sub_genes <- venn_df %>% filter(Region == reg) %>% dplyr::select(Gene)
    excel_list[[sheet_name]] <- sub_genes
  }
  
  out_file <- file.path(ml_out_dir, "Detailed_ML_Venn_Lists.xlsx")
  writexl::write_xlsx(excel_list, out_file)
  
  message(paste("✅ Detailed ML Gene Lists saved to:", out_file))
  
}

message("\n✅ [Script 2 v27.6 Completed] Proceed to Script 2.5.")


### ======================================================================================= ###
### Script 2.5: Enrichment Expansion (Disease & Reactome Patch) - v2.5.3 (Up/Down Split)    ###
### [기능] DO, Reactome, NCG 분석을 UP/DOWN으로 분리하여 수행하고 시각화 저장               ###
### ======================================================================================= ###

# --- 0. 라이브러리 로드 ---
message("--- [Script 2.5] Loading Libraries for DO & Reactome ---")
suppressMessages({
  if (!requireNamespace("BiocManager", quietly = TRUE)) install.packages("BiocManager")
  if (!requireNamespace("DOSE", quietly = TRUE)) BiocManager::install("DOSE")
  if (!requireNamespace("ReactomePA", quietly = TRUE)) BiocManager::install("ReactomePA")
  if (!requireNamespace("clusterProfiler", quietly = TRUE)) BiocManager::install("clusterProfiler")
  if (!requireNamespace("enrichplot", quietly = TRUE)) BiocManager::install("enrichplot")
  
  library(tidyverse); library(data.table); library(writexl)
  library(clusterProfiler); library(org.Hs.eg.db)
  library(DOSE); library(ReactomePA); library(enrichplot); library(ggplot2)
  library(ggnewscale) 
})

# --- 1. 설정 및 데이터 경로 ---
# [FIX-PATH] P-12 가 data_dir 에 암종 폴더를 추가했으므로 root_dir 도 맞춘다. #   Part 1 저장 경로: main_output_dir / COHORT_PLAN$cancer / 0_Base_Data 
root_dir <- "D:/Combined_Analysis_Results_v26_Normal-Recurrence DEG-ML(NR개량r)" 
if(!dir.exists(root_dir)) stop("!!! Root Directory not found. Run Script 1 & 2 first.")

# 분석할 트랙 정의
track_name <- if(exists("curr_set")) paste0("01_DEG_POOL_", curr_set) else "01_DEG_POOL"

# --- 헬퍼 함수: 모든 플롯 저장 ---
save_enrich_plots <- function(res, prefix, out_dir, n_show=20) {
  if(is.null(res) || nrow(res) == 0) return()
  
  # 저장 폴더 생성 (이미 있으면 통과)
  dir.create(out_dir, showWarnings = FALSE)
  
  # 저장 서브 폴더 (결과별 분리)
  plot_dir <- file.path(out_dir, prefix)
  dir.create(plot_dir, showWarnings = FALSE)
  
  message(paste("   -> Drawing plots for:", prefix))
  
  # 엑셀 저장 (중요)
  try({ write_xlsx(as.data.frame(res), file.path(plot_dir, paste0(prefix, "_Results.xlsx"))) }, silent=TRUE)
  
  # 1. Dotplot
  try({
    p_dot <- dotplot(res, showCategory=n_show) + ggtitle(paste(prefix, "Dotplot"))
    ggsave(file.path(plot_dir, "1_Dotplot.png"), p_dot, width=10, height=8)
  }, silent=TRUE)
  
  # 2. Barplot
  try({
    p_bar <- barplot(res, showCategory=n_show) + ggtitle(paste(prefix, "Barplot"))
    ggsave(file.path(plot_dir, "2_Barplot.png"), p_bar, width=10, height=8)
  }, silent=TRUE)
  
  # 3. Cnetplot (Network)
  try({
    p_cnet <- cnetplot(res, showCategory=5, circular=FALSE, colorEdge=TRUE) + ggtitle(paste(prefix, "Network"))
    ggsave(file.path(plot_dir, "3_Cnetplot.png"), p_cnet, width=12, height=10)
  }, silent=TRUE)
  
  # 4. Heatplot
  try({
    p_heat <- heatplot(res, showCategory=10) + ggtitle(paste(prefix, "Heatplot"))
    ggsave(file.path(plot_dir, "4_Heatplot.png"), p_heat, width=14, height=6)
  }, silent=TRUE)
  
  # 5. Emapplot (Enrichment Map)
  try({
    if(nrow(res) >= 2) { 
      res_sim <- pairwise_termsim(res) 
      p_emap <- emapplot(res_sim, showCategory=20) + ggtitle(paste(prefix, "Enrichment Map"))
      ggsave(file.path(plot_dir, "5_Emapplot.png"), p_emap, width=10, height=10)
    }
  }, silent=TRUE)
}

# --- 2. 메인 분석 루프 ---


message(paste0("\n>>> 🧬 Analyzing Disease & Reactome for: ", track_name))
track_name <- if(exists("curr_set")) paste0("01_DEG_POOL_", curr_set) else "01_DEG_POOL"
current_path <- file.path(root_dir, paste0("Result_", track_name))
enrich_dir <- file.path(current_path, "2_Enrichment_Gallery")
dir.create(enrich_dir, showWarnings = FALSE)

# DEG 결과 로드
deg_file <- file.path(current_path, "1_DEG_Volcano", "DEG_Results.tsv")
if(!file.exists(deg_file)) {
  stop("!! [Script 2.5] DEG_Results.tsv not found. Run Script 2 first.")
}

deg_res <- fread(deg_file)

# --- [FIX] 유전자 분리 (Up/Down) ---
message("   ... Splitting Genes into UP and DOWN lists ...")

# Up Genes
up_genes <- deg_res %>% filter(Significance == "Upregulated") %>% pull(Gene)
up_map <- bitr(up_genes, fromType="SYMBOL", toType="ENTREZID", OrgDb="org.Hs.eg.db")
up_ids <- up_map$ENTREZID

# Down Genes
down_genes <- deg_res %>% filter(Significance == "Downregulated") %>% pull(Gene)
down_map <- bitr(down_genes, fromType="SYMBOL", toType="ENTREZID", OrgDb="org.Hs.eg.db")
down_ids <- down_map$ENTREZID

message(paste("   -> Found", length(up_ids), "UP genes and", length(down_ids), "DOWN genes (Entrez Mapped)."))

# --- 분석 실행 함수 (재사용) ---
run_analysis_split <- function(gene_ids, type) {
  if(length(gene_ids) < 5) {
    message(paste("   [Skip]", type, ": Too few genes (<5)."))
    return()
  }
  
  # 1. Disease Ontology (DO)
  tryCatch({
    res_do <- enrichDO(gene = gene_ids, pvalueCutoff = 0.05, readable = TRUE)
    if(!is.null(res_do) && nrow(res_do) > 0) {
      save_enrich_plots(res_do, paste0("ORA_Disease_DO_", type), enrich_dir)
    } else {
      message(paste("      !! No significant DO terms for", type))
    }
  }, error = function(e) message(paste("      !! DO Error (", type, "):", e$message)))
  
  # 2. Reactome Pathway
  tryCatch({
    res_reac <- enrichPathway(gene = gene_ids, organism = "human", pvalueCutoff = 0.05, readable = TRUE)
    if(!is.null(res_reac) && nrow(res_reac) > 0) {
      save_enrich_plots(res_reac, paste0("ORA_Reactome_", type), enrich_dir)
    } else {
      message(paste("      !! No significant Reactome pathways for", type))
    }
  }, error = function(e) message(paste("      !! Reactome Error (", type, "):", e$message)))
  
  # 3. NCG (Cancer Genes)
  #   [FIX-NCG] DOSE 내부 NCG 주석 빌드(gsid2name)가 1열로 넘어와 항상 실패한다.
  #             선생님 코드 문제가 아니며 DO/Reactome 로 대체 가능 → 기본 비활성화.
  RUN_NCG <- FALSE
  if (RUN_NCG) tryCatch({
    res_ncg <- enrichNCG(gene = gene_ids, readable = TRUE)
    if(!is.null(res_ncg) && nrow(res_ncg) > 0) {
      save_enrich_plots(res_ncg, paste0("ORA_NCG_Cancer_", type), enrich_dir)
    }
  }, error = function(e) message(paste("      !! NCG Error (", type, "):", e$message)))
}

# --- 실행 ---
message("   ... Analyzing UPREGULATED Genes ...")
run_analysis_split(up_ids, "UP")

message("   ... Analyzing DOWNREGULATED Genes ...")
run_analysis_split(down_ids, "DOWN")



message("\n✅ [Script 2.5 v2.5.3] Disease/Reactome Analysis Split (UP/DOWN) Completed.")

### ======================================================================================= ###
### Script 2.6.1: GSEA Expansion (Disease & Reactome) - v27.6 (Full Visualization)          ###
### [기능] GSEA 수행 후 Ridgeplot 외에 Dotplot, Cnet, Heatplot, Emap 등 모든 시각화 생성    ###
### ======================================================================================= ###

# --- 0. 라이브러리 로드 ---
message("--- [Script 2.6.1] Loading Libraries for GSEA Viz ---")
suppressMessages({
  library(tidyverse); library(data.table); library(writexl)
  library(clusterProfiler); library(org.Hs.eg.db)
  library(DOSE); library(ReactomePA); library(enrichplot); library(ggplot2)
  library(ggnewscale)
})

# --- 1. 설정 및 데이터 경로 ---
# [FIX-PATH] P-12 가 data_dir 에 암종 폴더를 추가했으므로 root_dir 도 맞춘다. 
#   Part 1 저장 경로: main_output_dir / COHORT_PLAN$cancer / 0_Base_Data 
root_dir <- "D:/Combined_Analysis_Results_v26_Normal-Recurrence DEG-ML(NR개량r)" 
if(!dir.exists(root_dir)) stop("!!! Root Directory not found. Run Script 1 & 2 first.")

# 분석할 트랙 정의
track_name <- if(exists("curr_set")) paste0("01_DEG_POOL_", curr_set) else "01_DEG_POOL"

# --- 2. 메인 분석 루프 ---


message(paste0("\n>>> 🌊 Running GSEA Full Viz for: ", track_name))
track_name <- if(exists("curr_set")) paste0("01_DEG_POOL_", curr_set) else "01_DEG_POOL"
current_path <- file.path(root_dir, paste0("Result_", track_name))
enrich_dir <- file.path(current_path, "2_Enrichment_Gallery")
dir.create(enrich_dir, showWarnings = FALSE)

# DEG 결과 로드
deg_file <- file.path(current_path, "1_DEG_Volcano", "DEG_Results.tsv")
if(!file.exists(deg_file)) {
  stop("!! [Script 2.6.1] DEG_Results.tsv not found. Run Script 2 first.")
}

deg_res <- fread(deg_file)

# --- [준비] GSEA용 랭킹 리스트 생성 ---
message("   ... Preparing Ranked Gene List ...")

# 1. Entrez ID 변환
deg_mapped <- deg_res %>% 
  mutate(Entrez = mapIds(org.Hs.eg.db, keys=Gene, column="ENTREZID", keytype="SYMBOL", multiVals="first")) %>%
  filter(!is.na(Entrez))

# 2. logFC 기준으로 정렬 (내림차순)
gene_list <- deg_mapped$logFC
names(gene_list) <- deg_mapped$Entrez
gene_list <- sort(gene_list, decreasing = TRUE)

message(paste("   -> Ranked List Created: ", length(gene_list), "genes."))

# --- 3. GSEA 실행 및 시각화 함수 ---
run_gsea_full_viz <- function(glist, prefix) { 
  
  out_path <- file.path(enrich_dir, prefix)
  dir.create(out_path, showWarnings = FALSE)
  
  res <- NULL
  
  # (A) Disease Ontology GSEA
  if(prefix == "GSEA_Disease_DO") {
    message("   ... Running GSEA: Disease Ontology ...")
    tryCatch({
      res <- gseDO(geneList     = glist,
                   minGSSize    = 15,     # 10에서 15로 상향 조정
                   maxGSSize    = 500,    # 추가
                   eps          = 0,      # 추가
                   pvalueCutoff = 0.05,
                   pAdjustMethod = "BH",
                   verbose      = FALSE)
    }, error=function(e) message("      !! GSEA DO Error: ", e$message))
  }
  
  # (B) Reactome Pathway GSEA
  if(prefix == "GSEA_Reactome") {
    message("   ... Running GSEA: Reactome Pathway ...")
    tryCatch({
      res <- gsePathway(geneList     = glist, 
                        organism     = "human",
                        minGSSize    = 15,     
                        maxGSSize    = 500,    
                        # [FIX] ReactomePA 버전 충돌 유발 인자(eps = 0) 삭제
                        pvalueCutoff = 0.05,
                        pAdjustMethod = "BH",
                        verbose      = FALSE)
    }, error=function(e) message("      !! GSEA Reactome Error: ", e$message))
  }
  
  # --- 결과 저장 및 Full 시각화 ---
  if(!is.null(res) && nrow(res) > 0) {
    
    # [중요] ID 변환 (Entrez -> Symbol) - 시각화를 위해 필수
    try({ res <- setReadable(res, OrgDb = org.Hs.eg.db, keyType = "ENTREZID") }, silent=T)
    
    message(paste("      -> Generating 5 Types of Plots for:", prefix))
    
    # 1. 엑셀 저장
    write_xlsx(as.data.frame(res), file.path(out_path, paste0(prefix, "_Results.xlsx")))
    
    # 2. Dotplot (GSEA 분포)
    try({
      p_dot <- dotplot(res, showCategory=20) + ggtitle(paste(prefix, "Dotplot"))
      ggsave(file.path(out_path, "1_Dotplot.png"), p_dot, width=10, height=8)
    }, silent=T)
    
    # 3. Ridgeplot (GSEA 전용)
    try({
      p_ridge <- ridgeplot(res, showCategory=20) + ggtitle(paste(prefix, "Ridgeplot"))
      ggsave(file.path(out_path, "2_Ridgeplot.png"), p_ridge, width=10, height=8)
    }, silent=T)
    
    # 4. GSEA Running Score (Top 3)
    try({
      top_n <- min(3, nrow(res))
      p_gsea <- gseaplot2(res, geneSetID = 1:top_n, pvalue_table = TRUE, title = paste(prefix, "Top", top_n))
      ggsave(file.path(out_path, "3_Running_Score.png"), p_gsea, width=10, height=8)
    }, silent=T)
    
    # 5. Cnetplot (네트워크 - foldChange 적용)
    try({
      p_cnet <- cnetplot(res, showCategory=5, foldChange=glist, circular=FALSE, colorEdge=TRUE) + 
        ggtitle(paste(prefix, "Network"))
      ggsave(file.path(out_path, "4_Cnetplot.png"), p_cnet, width=13, height=10)
    }, silent=T)
    
    # 6. Heatplot (히트맵 - foldChange 적용)
    try({
      p_heat <- heatplot(res, showCategory=10, foldChange=glist) + ggtitle(paste(prefix, "Heatplot"))
      ggsave(file.path(out_path, "5_Heatplot.png"), p_heat, width=15, height=6)
    }, silent=T)
    
    # 7. Emapplot (유사성 맵)
    try({
      if(nrow(res) >= 2) {
        res_sim <- pairwise_termsim(res)
        p_emap <- emapplot(res_sim, showCategory=20) + ggtitle(paste(prefix, "Enrichment Map"))
        ggsave(file.path(out_path, "6_Emapplot.png"), p_emap, width=10, height=10)
      }
    }, silent=T)
    
    message(paste("      ✅", prefix, "Complete."))
    
  } else {
    message(paste("      !! No significant results for", prefix))
  }
}

# --- 실행 ---
run_gsea_full_viz(gene_list, "GSEA_Disease_DO")
run_gsea_full_viz(gene_list, "GSEA_Reactome")


message("\n✅ [Script 2.6.1] GSEA Full Visualization Completed Successfully!")

### ======================================================================================= ###
### [FIXED] Script 2.7: KEGG Pathway Visualization (Pathview) - v1.1 (Safety Patch)         ###
### ======================================================================================= ###

# --- 0. 라이브러리 로드 ---
message("--- [Script 2.7 Fixed] Loading Pathview Libraries ---")
suppressMessages({
  if (!requireNamespace("BiocManager", quietly = TRUE)) install.packages("BiocManager")
  if (!requireNamespace("pathview", quietly = TRUE)) BiocManager::install("pathview")
  if (!requireNamespace("org.Hs.eg.db", quietly = TRUE)) BiocManager::install("org.Hs.eg.db")
  
  library(pathview)
  library(tidyverse)
  library(data.table)
  library(org.Hs.eg.db)
})

# --- 1. 설정 및 데이터 로드 ---
# [FIX-PATH] P-12 가 data_dir 에 암종 폴더를 추가했으므로 root_dir 도 맞춘다. 
#   Part 1 저장 경로: main_output_dir / COHORT_PLAN$cancer / 0_Base_Data
root_dir <- "D:/Combined_Analysis_Results_v26_Normal-Recurrence DEG-ML(NR개량r)" 
if(!dir.exists(root_dir)) stop("!!! Root Directory not found. Run Script 1 & 2 first.")

# 분석할 트랙 (Full Data 사용)
track_name <- if(exists("curr_set")) paste0("01_DEG_POOL_", curr_set) else "01_DEG_POOL"

current_path <- file.path(root_dir, paste0("Result_", track_name))

# DEG 파일 로드
deg_file <- file.path(current_path, "1_DEG_Volcano", "DEG_Results.tsv")
if(!file.exists(deg_file)) stop("!!! DEG Results not found. Run Script 2 first.")

deg_res <- fread(deg_file)

# 결과 저장 폴더
pathview_dir <- file.path(current_path, "2_Enrichment_Gallery", "KEGG_Pathview_Maps")
dir.create(pathview_dir, recursive = TRUE, showWarnings = FALSE)

# --- 2. 데이터 전처리 (Gene Symbol -> Entrez ID & LogFC 추출) [FIXED] ---
message("-> Preparing Gene Data for Pathview (Safety Mode)...")

# [수정됨] 안전한 데이터 변환 로직
# 1. Tibble로 변환하여 data.table 충돌 방지
deg_tib <- as_tibble(deg_res)

# 2. ID 매핑을 파이프라인 밖에서 수행하여 벡터 확실성 보장
# (mapIds가 간혹 list나 Rle 객체를 반환하여 slice 에러를 유발하는 것 방지)
tryCatch({
  entrez_ids <- mapIds(org.Hs.eg.db, 
                       keys = deg_tib$Gene, 
                       column = "ENTREZID", 
                       keytype = "SYMBOL", 
                       multiVals = "first")
}, error = function(e) {
  stop("!! Org.Hs.eg.db 매핑 실패. 라이브러리가 올바르게 설치되었는지 확인하세요.")
})

# 3. 데이터 결합 및 중복 제거
deg_mapped <- deg_tib %>%
  mutate(Entrez = as.character(entrez_ids)) %>% # 문자열로 강제 변환
  filter(!is.na(Entrez)) %>%
  group_by(Entrez) %>%
  arrange(desc(abs(logFC))) %>% # LogFC 절댓값이 가장 큰 것 우선
  dplyr::slice(1) %>%           # 각 Entrez ID당 1개만 선택 (dplyr:: 명시)
  ungroup()

# Pathview 입력용 벡터 생성 (이름: EntrezID, 값: LogFC)
gene_data <- deg_mapped$logFC
names(gene_data) <- deg_mapped$Entrez

message(paste("-> Mapped genes ready:", length(gene_data)))


# --- 3. 분석할 Pathway ID 선정 ---
target_pathways <- c()

# (A) [GBM 필수] 교모세포종 연구 필수 Pathway
gbm_essential <- c(
  "hsa05214", # Glioma (가장 중요)
  "hsa04110", # Cell cycle (암세포 증식)
  "hsa04151", # PI3K-Akt signaling pathway (생존/증식)
  "hsa04115", # p53 signaling pathway (세포 사멸)
  "hsa04510", # Focal adhesion (전이/침투)
  "hsa05200"  # Pathways in cancer (종합)
)
target_pathways <- c(target_pathways, gbm_essential)

# (B) [데이터 기반] GSEA 결과에서 Top 5 Pathway 자동 추출
gsea_file <- file.path(current_path, "2_Enrichment_Gallery", "GSEA_KEGG", "GSEA_KEGG_Results.xlsx")
if(file.exists(gsea_file)) {
  library(readxl)
  tryCatch({
    gsea_res <- read_excel(gsea_file)
    # 유의한 것 중 상위 5개 (ID 추출)
    top_gsea <- gsea_res %>% 
      arrange(p.adjust) %>% 
      head(5) %>% 
      pull(ID)
    
    message("-> Auto-detected Top 5 GSEA Pathways added.")
    target_pathways <- unique(c(target_pathways, top_gsea))
  }, error = function(e) message("-> GSEA file load failed, skipping auto-detection."))
}

message(paste("-> Total Pathways to Visualize:", length(target_pathways)))


# --- 4. Pathview 실행 (Loop) ---
message("-> Generating Pathway Maps (This may take a moment)...")

# Pathview는 작업 디렉토리에 파일을 생성하므로, 임시로 작업 폴더를 변경합니다.
old_wd <- getwd()
setwd(pathview_dir)

for(pid in target_pathways) {
  tryCatch({
    # hsa 코드 제거 (숫자만 남김)
    clean_pid <- gsub("hsa", "", pid)
    
    pathview(gene.data = gene_data, 
             pathway.id = clean_pid, 
             species    = "hsa", 
             limit      = list(gene=max(abs(gene_data)), cpd=1), # 색상 스케일 자동 조정
             low        = list(gene="green", cpd="blue"),  # Down: Green
             mid        = list(gene="gray", cpd="gray"),
             high       = list(gene="red", cpd="yellow"),  # Up: Red
             kegg.native = TRUE, # 실제 KEGG 지도 사용
             out.suffix = "GBM_Analysis") # 파일명 접미사
    
    message(paste("  [v] Generated Map for:", pid))
    
  }, error = function(e) {
    message(paste("  [!] Error generating map for", pid, ":", e$message))
  })
}

# 작업 디렉토리 원상복구
setwd(old_wd)

# --- 5. 불필요한 XML/Temp 파일 정리 ---
xml_files <- list.files(pathview_dir, pattern = "\\.xml$", full.names = TRUE)
if(length(xml_files) > 0) file.remove(xml_files)

# PNG 파일도 정리 (Pathview가 생성하는 png 중 원본 제거)
# (선택 사항: 원본 KEGG 맵이 필요하면 이 부분은 주석 처리하세요)
png_files <- list.files(pathview_dir, pattern = "\\.png$", full.names = TRUE)


message("\n✅ [Script 2.7 Completed] KEGG Pathway Maps 저장 완료.")
message(paste("-> 결과 폴더:", pathview_dir))
message("-> 팁: 빨간색 박스는 Upregulated, 초록색 박스는 Downregulated 유전자를 의미합니다.")


### ======================================================================================= ###
### Script 5 Master Integration - v33.0 (Hybrid Dual-Ensemble Edition)
### [타겟] Normal vs Primary (D:/Combined_Analysis_Results_v26_Normal-Recurrence DEG-ML(NR개량r))
### [개량]  Python Math Engine 브릿지 (reticulate) 추가 및 Meta-Stacking 준비
### ======================================================================================= ###

# --- 0. 라이브러리 로드 및 멀티코어 설정 ---
message("--- [Master Script 5] Starting Ultimate ML Pipeline (v33.0 Hybrid Edition) ---")
suppressMessages({
  #  [PATCH 1-1] reticulate 패키지 추가 (glmnet은 기존에 있으므로 유지)
  pkgs <- c("mboost", "pls", "MASS", "naivebayes", "gbm", "doParallel", 
            "xgboost", "caret", "glmnet", "randomForest", "e1071", "pROC", 
            "writexl", "data.table", "tidyverse", "nnet", "kknn", "viridis", "ggplot2",
            "survival")   # [PY-OFF] R-Python 브릿지 패키지 제거 
  new_pkgs <- pkgs[!(pkgs %in% installed.packages()[,"Package"])]
  if(length(new_pkgs)) install.packages(new_pkgs)
  
  library(tidyverse); library(caret); library(glmnet); library(randomForest)
  library(e1071); library(pROC); library(writexl); library(data.table)
  library(xgboost); library(mboost); library(pls); library(MASS)
  library(naivebayes); library(gbm); library(parallel); library(doParallel)
  library(nnet); library(kknn); library(viridis); library(ggplot2)
  library(survival)
  
  lgbm_avail <- FALSE
  if(requireNamespace("lightgbm", quietly=TRUE)) { library(lightgbm); lgbm_avail <- TRUE }
})

try({ 
  safe_cores <- 6  # 6개 또는 8개 지정
  cl <- makePSOCKcluster(safe_cores)
  registerDoParallel(cl)
  message(sprintf("🛡️ [노트북 발열 예방] CPU 사용을 고성능 코어 %d개로 제한하여 셧다운을 방지합니다.", safe_cores))
}, silent=TRUE)

# --- 1. 공통 헬퍼 함수 및 경로 설정 ---
save_triple_combo <- function(plot_obj, out_dir, file_prefix, width=8, height=6) {
  if(!dir.exists(out_dir)) dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)
  tryCatch({
    ggsave(filename = file.path(out_dir, paste0(file_prefix, ".pdf")), plot = plot_obj, width = width, height = height)
    ggsave(filename = file.path(out_dir, paste0(file_prefix, ".jpg")), plot = plot_obj, width = width, height = height, dpi = 300)
  }, error = function(e) message(paste("    !! Save Error:", e$message)))
}

# [FIX-PATH] P-12 가 data_dir 에 암종 폴더를 추가했으므로 root_dir 도 맞춘다. 
#   Part 1 저장 경로: main_output_dir / COHORT_PLAN$cancer / 0_Base_Data 
root_dir <- "D:/Combined_Analysis_Results_v26_Normal-Recurrence DEG-ML(NR개량r)" 
data_dir <- file.path(root_dir, "0_Base_Data")

# =========================================================================
#  [PY-OFF 개량6] [1.5] Python Math Engine 생성·연결 블록 제거
#   calc_OTEMR_python · calc_ABGO_python 은 정의만 되고 호출되지 않았다 (F04_WASS · F05_KS 가 R 로 대체).
#   gbm_math_engines.py 파일도 더 이상 만들지 않는다.
# =========================================================================

# [교정] F07_MCRA 및 F08_TSPS 수식 가동을 위한 누락 함수 2종 주입
calc_MCRA_logic <- function(g, ml_imp, deg) {
  sapply(g, function(x) {
    imp <- if(x %in% ml_imp$Gene) ml_imp$Overall[ml_imp$Gene == x][1] else 0
    lfc <- if(x %in% deg$Gene) abs(deg$logFC[deg$Gene == x][1]) else 0
    pval <- if(x %in% deg$Gene) -log10(deg$adj.P.Val[deg$Gene == x][1] + 1e-10) else 0
    return((imp * 0.4) + (lfc * pval * 0.6))
  })
}

calc_TSPS_logic <- function(g, expr, meta) {
  sapply(g, function(x) {
    vals_n <- as.numeric(expr[x, meta$Sample[meta$Group == "Normal"]])
    vals_p <- as.numeric(expr[x, meta$Sample[meta$Group == "Recurrence"]])
    if(length(vals_n) < 3 || length(vals_p) < 3) return(0)
    t_res <- tryCatch(t.test(vals_p, vals_n), error = function(e) NULL)
    if(is.null(t_res)) return(0)
    return(abs(t_res$statistic))
  })
}

#  [개편됨] 변산스 투트랙 삭제 -> 단일 트랙으로 통일
track_name <- if(exists("curr_set")) paste0("01_DEG_POOL_", curr_set) else "01_DEG_POOL"

message(paste0("\n", strrep("=", 65)))
message(paste0("### 🚀 Running ML Pipeline for Single Track: ", track_name))
message(paste0(strrep("=", 65)))

tourn_dir <- file.path(root_dir, paste0("Result_", track_name), "13_Ultimate_Advanced_Analysis", "3_ML_Tournament")
eval_dir  <- file.path(root_dir, paste0("Result_", track_name), "13_Ultimate_Advanced_Analysis", "4_ML_Model_Evaluation")
dir.create(tourn_dir, recursive = TRUE, showWarnings = FALSE)
dir.create(eval_dir, recursive = TRUE, showWarnings = FALSE)

# --- 2. 데이터 로드 ---
message("-> Loading TRAINING Meta & Expression Data...")
meta <- if(exists("curr_set")) readRDS(file.path(data_dir, paste0("Combined_Meta_", curr_set, ".rds"))) else readRDS(file.path(data_dir, "Combined_Meta_TRAIN.rds"))
expr <- if(exists("curr_set")) readRDS(file.path(data_dir, paste0("Combined_Expr_", curr_set, ".rds"))) else readRDS(file.path(data_dir, "Combined_Expr_TRAIN.rds"))

if(!"Sample" %in% colnames(meta)) {
  if("Sample_ID" %in% colnames(meta)) meta <- meta %>% dplyr::rename(Sample = Sample_ID)
  else meta <- meta %>% rownames_to_column("Sample")
}
meta$Sample <- gsub("\\.", "-", meta$Sample)
colnames(expr) <- gsub("\\.", "-", colnames(expr))

common <- intersect(meta$Sample, colnames(expr))
meta <- meta %>% filter(Sample %in% common)
expr <- expr[, common]

# --- 3. 기본 ML 데이터셋 뼈대 구축 ---
# [교정: Z-score 가교 형성] 학습용 원형 log2 발현 행렬 전체를 학습 직전 시점에만 실시간 Z-score 표준화로 변환합니다 [1, 1.1.2].
# (이 가교 연산을 통해 훈련 데이터가 Z-score가 되어, 이미 Z-score로 정밀 가공된 외부 검증셋과 물리적 스케일이 완벽히 일치하게 됩니다.)
expr_scaled <- t(scale(t(expr)))
expr_scaled[is.na(expr_scaled)] <- 0
# ══════════════════════════════════════════════════════════════════════════
# [EXT-NORM S5-a] 스케일러 동결 — 통합형 S5-a 이식
#   기존 scale() 은 평균/SD 를 계산하고 즉시 버렸다. 그래서 외부 코호트는
#   자기 평균/SD(indep_z)로만 z 를 만들 수 있었고, 같은 표본의 z 값이
#   그 코호트의 군 구성비에 따라 달라졌다(외부 Specificity 0 의 유력 원인).
#   학습 결과는 수학적으로 동일하다 — 아래 stopifnot 이 자동 검증한다.
# ══════════════════════════════════════════════════════════════════════════
FROZEN_SCALER <- list(mu = rowMeans(expr, na.rm = TRUE),
                      sd = apply(expr, 1, sd, na.rm = TRUE),
                      genes = rownames(expr),
                      src = "TRAIN 원발 기준 정렬 log2(TPM+1) · 분석 표본 전 클래스 (기준 원발 제외)",
                      n_samples = ncol(expr), created = Sys.time())
FROZEN_SCALER$sd[!is.finite(FROZEN_SCALER$sd) | FROZEN_SCALER$sd == 0] <- 1
.fz_chk <- sweep(sweep(expr, 1, FROZEN_SCALER$mu, "-"), 1, FROZEN_SCALER$sd, "/")
.fz_chk[!is.finite(.fz_chk)] <- 0
stopifnot("[S5-a] 스케일러 동결 검증 실패 — scale() 결과와 불일치" =
            max(abs(.fz_chk - expr_scaled), na.rm = TRUE) < 1e-8)
rm(.fz_chk)
saveRDS(FROZEN_SCALER, file.path(data_dir, "Frozen_Scaler.rds"))
message(sprintf("   ✓ [S5-a] 스케일러 동결: %d 유전자 · %d 샘플", length(FROZEN_SCALER$genes), ncol(expr)))

# [버그 수정 완료] 원본 expr이 아닌 정규화 완료된 expr_scaled를 명시적으로 사용합니다.
ml_dat_raw <- t(expr_scaled) %>% as.data.frame() %>%
  rownames_to_column("Sample") %>%
  left_join(meta %>% dplyr::select(Sample, Group), by="Sample") %>%
  filter(Group %in% c("Normal", "Recurrence")) %>%
  mutate(Group = factor(Group, levels = c("Normal", "Recurrence"), labels = c("Control", "Case"))) %>%
  arrange(Sample) %>%          
  column_to_rownames("Sample") 

#  안전한 컬럼명 맵핑 및 NA 처리
# [FIX-GK-NAMEMAP 261017f] 안전 이름(make.names) → 원래 심볼 대응표를 '이름을 바꾸는 이 자리'에서 만든다 (같은 호출이라 정확히 일치)
#   1차 ML(caret)은 HLA-DQA1 같은 이름을 못 써서 HLA.DQA1 로 학습한다. 발현 행렬 · DEG 표 · Cox 는 원래 심볼을 쓴다.
ML_SAFE2ORIG <- stats::setNames(colnames(ml_dat_raw), make.names(colnames(ml_dat_raw), unique = TRUE))
colnames(ml_dat_raw) <- names(ML_SAFE2ORIG)
message(sprintf("   [FIX-GK-NAMEMAP] make.names 로 이름이 바뀐 유전자 %d개 · 충돌 %d건 (0 이 정상)",
                sum(names(ML_SAFE2ORIG) != ML_SAFE2ORIG), sum(duplicated(make.names(ML_SAFE2ORIG)))))
ml_dat_raw[is.na(ml_dat_raw)] <- 0; is.na(ml_dat_raw) <- sapply(ml_dat_raw, is.infinite); ml_dat_raw[is.na(ml_dat_raw)] <- 0

# =========================================================================
#  [DEG 기반 Feature Selection — v34.0 정책]
#  - head 리밋 없음 (자연 분포 보존)
#  - 강제 편입 없음 (모든 유전자는 DEG 통계 기준으로만 진입)
# =========================================================================
message("-> [Biological Funnel] Loading DEG Results (Natural Distribution Policy)...")
deg_file_path <- file.path(root_dir, paste0("Result_", track_name), "1_DEG_Volcano", "DEG_Results.tsv")

if(!file.exists(deg_file_path)) {
  stop("!! ERROR: DEG_Results.tsv not found. Please run Script 2 first.")
}

deg_res <- fread(deg_file_path) %>% as.data.frame()
if(!"Gene" %in% colnames(deg_res) && "X" %in% colnames(deg_res)) deg_res <- deg_res %>% rename(Gene = X)
deg_res <- deg_res %>% filter(!is.na(adj.P.Val) & !is.na(logFC))

sig_deg <- deg_res %>% filter(adj.P.Val < 0.05 & abs(logFC) > 1.0)

# UP / DOWN — head 리밋 제거
top_up   <- sig_deg %>% filter(logFC > 0) %>% arrange(desc(logFC))
top_down <- sig_deg %>% filter(logFC < 0) %>% arrange(logFC)
deg_pool_genes <- unique(c(top_up$Gene, top_down$Gene))
deg_pool_genes_safe <- make.names(deg_pool_genes)

n_up   <- nrow(top_up)
n_down <- nrow(top_down)
skew   <- ifelse(n_down > 0, n_up / n_down, NA)

message(sprintf("   -> DEG Pool: %d total | UP=%d, DOWN=%d, skew=%.2f",
                length(deg_pool_genes), n_up, n_down, skew))
message("   -> Policy: No head limit, no force inclusion (v34.0)")

# 최종 ML 풀 = DEG 통과 ∩ 매트릭스 존재 유전자
final_ml_pool_safe <- intersect(deg_pool_genes_safe, colnames(ml_dat_raw))

# 풀 구성 메타 (manuscript Methods reproducibility)
meta_report <- list(
  Summary = data.frame(
    Step  = c("Initial Sig DEGs", "UP Genes", "DOWN Genes", "Total DEG Pool",
              "In Expression Matrix (Final ML Pool)"),
    Count = c(nrow(sig_deg), n_up, n_down, length(deg_pool_genes_safe),
              length(final_ml_pool_safe))
  ),
  Build_Policy = data.frame(
    Item  = c("P_Cutoff", "LogFC_Cutoff", "Head_Limit", "UP_DOWN_Cap",
              "Force_Inclusion", "Skew_Ratio_UP_DOWN"),
    Value = c("adj.P.Val < 0.05", "|logFC| > 1.0 (정렬 log2 공간)", "None (natural)", "None",
              "None (no required markers)", sprintf("%.3f", skew))
  ),
  Top_Up_Genes   = top_up,
  Top_Down_Genes = top_down
)
write_xlsx(meta_report, file.path(tourn_dir, "00_DEG_Pool_Construction_Meta.xlsx"))
message("   -> ✅ Saved: 00_DEG_Pool_Construction_Meta.xlsx (v34.0 policy)")

# 🚨 [긴급 패치] DEG가 2개 미만일 경우를 대비한 안전 장치 및 벡터화 완벽 차단
if(length(final_ml_pool_safe) < 2) {
  message("   !! [경고] DEG 기준을 통과한 유전자가 2개 미만입니다. 에러 방지를 위해 limma P-Value 기준 상위 50개 유전자를 임시 편입합니다.")
  
  # [교정] Z-score에 의해 평탄화된 분산 값 대신, 정규화 여부와 상관없이 유의한 순위 정보를 보존하는 P-Value 기준으로 마커 후보군을 복원합니다.
  top_p_genes <- deg_res %>% 
    arrange(P.Value) %>% 
    head(50) %>% 
    pull(Gene)
  
  final_ml_pool_safe <- intersect(make.names(top_p_genes), colnames(ml_dat_raw))
}

# ML용 데이터프레임 슬라이싱 (drop=FALSE 로 구조 붕괴 원천 차단)
ml_dat <- ml_dat_raw[, c(final_ml_pool_safe, "Group"), drop=FALSE]

if(exists("rf_imp_df")) {
  ml_imp_df <- rf_imp_df %>% dplyr::rename(Overall = RF_Importance)
} else {
  ml_imp_df <- data.frame(Gene = final_ml_pool_safe, Overall = 1)
}

message("\n=========================================================================")
message("### [PART 1] 200+ Base Models Tournament ###")
message("=========================================================================")

#  [PATCH] 100% 동기화된 run_fs 및 run_clf (에러 방지 로직 적용)
run_fs <- function(method, dat) { set.seed(123)
  x <- as.matrix(dat %>% dplyr::select(-Group)); y <- dat$Group; selected <- colnames(x)
  tryCatch({
    if(grepl("Lasso", method)) { fit <- cv.glmnet(x, as.numeric(y)-1, family="binomial", alpha=1); selected <- rownames(coef(fit, s="lambda.min"))[coef(fit, s="lambda.min")[,1]!=0]; selected <- selected[selected != "(Intercept)"]
    } else if(grepl("Ridge", method)) { fit <- cv.glmnet(x, as.numeric(y)-1, family="binomial", alpha=0); selected <- names(sort(abs(coef(fit, s="lambda.min")[-1,1]), decreasing=T))[1:50]
    } else if(grepl("Enet", method)) { a <- as.numeric(str_extract(method, "0\\.[0-9]+")); if(is.na(a)) a <- 0.5; fit <- cv.glmnet(x, as.numeric(y)-1, family="binomial", alpha=a); selected <- rownames(coef(fit, s="lambda.min"))[coef(fit, s="lambda.min")[,1]!=0]; selected <- selected[selected != "(Intercept)"]
    } else if(grepl("glmBoost", method)) { suppressWarnings({ fit <- mboost::glmboost(Group ~ ., data=dat, family=mboost::Binomial()); selected <- unique(names(coef(fit)[abs(coef(fit)) > 0])); selected <- selected[selected != "(Intercept)"] })
    } else if(grepl("RF", method)) { fit <- randomForest(Group ~ ., data=dat, ntree=300); imp <- importance(fit); selected <- rownames(imp)[order(imp[,"MeanDecreaseGini"], decreasing=T)][1:30]
    } else if(grepl("Stepglm", method)) { small_dat <- dat[, c(head(colnames(x), 30), "Group")]; null <- glm(Group ~ 1, data=small_dat, family="binomial"); full <- glm(Group ~ ., data=small_dat, family="binomial"); suppressWarnings({ fit <- MASS::stepAIC(null, scope=list(lower=null, upper=full), direction="both", trace=0) }); selected <- names(coef(fit))[-1] }
    else if(grepl("plsRglm", method)) { selected <- colnames(x)[1:min(30, ncol(x))] }
  }, error=function(e) { return(colnames(x)[1:10]) })
  if(length(selected) < 2) selected <- colnames(x)[1:5]
  return(intersect(make.names(selected), colnames(dat)))
}

# [NNET-FIX 개량6] nnet 은 가중치 수가 MaxNWts(기본 1000)를 넘으면 실패한다 — 입력 p 개 · 은닉 5개면 5p+11 개.
#   개량5: 특징 선택 없는 'NeuralNet' 조합(N-P 3,126 · N-R 2,714 유전자)이 조용히 실패, p ≥ 199 인 조합은 은닉 5 칸만 실패.
#   개량6: MaxNWts 를 입력 수에 맞추고, 입력이 NNET_MAX_INPUT 을 넘으면(BFGS 메모리 ∝ 가중치²) 맞추지 않고 실패 기록에 남긴다.
NNET_MAX_INPUT <- 1000   # [NNET-CAP 261012c] 개량5 에서 은닉 1칸이라도 맞던 입력 상한(≈997)에 맞춤 — 그 이하 조합은 새로 빠지지 않음 (1,000 입력 · 은닉 5: 약 25초 · 140MB)
run_clf <- function(method, dat, ctrl) { set.seed(123)
  model_obj <- NULL; auc_val <- 0.5; sens_val <- NA; spec_val <- NA; err_msg <- NA_character_   # [FIT-LOG 개량6]
  tryCatch({
    if(method == "SVM") fit <- train(Group ~ ., data=dat, method="svmRadial", trControl=ctrl, metric="ROC", preProcess=c("center","scale"))
    else if(method == "RF") fit <- train(Group ~ ., data=dat, method="rf", trControl=ctrl, metric="ROC")
    else if(method == "LDA") fit <- train(Group ~ ., data=dat, method="lda", trControl=ctrl, metric="ROC")
    else if(method == "NaiveBayes") fit <- train(Group ~ ., data=dat, method="naive_bayes", trControl=ctrl, metric="ROC")
    else if(method == "kNN") fit <- train(Group ~ ., data=dat, method="knn", trControl=ctrl, metric="ROC", preProcess=c("center","scale"))
    else if(method == "NeuralNet") { .p_in <- ncol(dat) - 1L   # [NNET-FIX 개량6]
      if (.p_in > NNET_MAX_INPUT) stop(sprintf("NeuralNet 입력 %d개 > %d — nnet(BFGS) 메모리 한도로 적합하지 않음", .p_in, NNET_MAX_INPUT))
      fit <- train(Group ~ ., data=dat, method="nnet", trControl=ctrl, metric="ROC", preProcess=c("center","scale"), trace=FALSE, tuneLength=3, MaxNWts = (.p_in + 1L) * 5L + 6L) }
    else if(method == "XGBoost") fit <- train(Group ~ ., data=dat, method=XGB_COMPAT, trControl=ctrl, metric="ROC")   # [XGB-COMPAT 261012d] caret 기본 격자(108) 그대로 · 부스터를 리스트로 감싼 호환 래퍼
    else if(method == "LightGBM") fit <- train(Group ~ ., data=dat, method="lightgbm", trControl=ctrl, metric="ROC", verbose=-1)
    else if(method == "GBM") fit <- train(Group ~ ., data=dat, method="gbm", trControl=ctrl, metric="ROC", verbose=FALSE)
    else if(grepl("Enet", method) || grepl("Lasso", method) || grepl("Ridge", method)) { a <- 0.5; if(grepl("Lasso", method)) a <- 1; if(grepl("Ridge", method)) a <- 0; if(grepl("alpha=", method)) a <- as.numeric(str_extract(method, "0\\.[0-9]+")); fit <- train(Group ~ ., data=dat, method="glmnet", trControl=ctrl, metric="ROC", tuneGrid=expand.grid(alpha=a, lambda=seq(0.001,0.1,length=5))) }
    else if(method == "glmBoost") fit <- train(Group ~ ., data=dat, method="glmboost", trControl=ctrl, metric="ROC")
    else if(method == "plsRglm") fit <- train(Group ~ ., data=dat, method="pls", trControl=ctrl, metric="ROC") 
    else fit <- train(Group ~ ., data=dat, method="rf", trControl=ctrl, metric="ROC")
    
    if(!is.null(fit) && "results" %in% names(fit)) {
      model_obj <- fit
      if("ROC" %in% colnames(fit$results) && any(!is.na(fit$results$ROC))) {
        best_idx <- which.max(fit$results$ROC)
        if(length(best_idx) > 0 && !is.na(best_idx)) {
          auc_val  <- as.numeric(fit$results$ROC[best_idx])
          sens_val <- as.numeric(fit$results$Sens[best_idx])
          spec_val <- as.numeric(fit$results$Spec[best_idx])
        }
      }
    }
    if (!is.null(model_obj) && (!"ROC" %in% colnames(model_obj$results) || all(is.na(model_obj$results$ROC))))
      err_msg <- "모든 튜닝 조합에서 ROC 계산 실패"   # [FIT-LOG 개량6]
  }, error=function(e) { err_msg <<- conditionMessage(e) })
  
  if(length(auc_val) == 0 || is.na(auc_val)) auc_val <- 0.5
  return(list(model=model_obj, auc=auc_val, sens=sens_val, spec=spec_val, err=err_msg))
}

fs_list <- c("Lasso", "Ridge", "glmBoost", "RF", "Stepglm", "plsRglm", paste0("Enet [alpha=", seq(0.2, 0.8, 0.2), "]"))
# ══════════════════════════════════════════════════════════════════════════
# [XGB-COMPAT 261012d] XGBoost 를 caret 7.0-1 × xgboost 3.x 에서 다시 쓰게 하는 호환 래퍼
#   원인: xgboost 3.x 의 xgb.train() 결과(부스터)는 원소를 덧붙일 수 없는 ALTREP 리스트다. caret 의 'xgbTree' 는
#         학습 직후 modelFit$xNames <- … 처럼 부스터에 필드를 붙이므로 매 fold 가
#         "ALTLIST classes must provide a Set_elt method" 로 실패 → 11개 조합이 ROC 전부 NA 로 조용히 빠졌다
#         (topepo/caret#1412 · 개량5 로그: 'NAs :108' 11회).
#   처리: caret 사용자 정의 모델 — 부스터를 일반 리스트(list(booster = …))로 감싸 caret 이 필드를 붙일 곳을 준다.
#         튜닝 변수 · 기본 격자(tuneLength 3 → 108)는 caret 의 xgbTree 정의를 그대로 가져온다.
#         nrounds 하위 모델 예측(iterationrange — 버전마다 끝값 포함 여부가 다름)은 쓰지 않고 격자 행마다 따로 적합한다.
#         caret 병렬 작업자와 겹치지 않게 nthread = 1.
#   안전: 아래 자가 시험(작은 모의 자료로 caret::train 한 번)이 실패하면 XGBoost 를 목록에서 빼고 그 사실을 로그에 남긴다.
# ══════════════════════════════════════════════════════════════════════════
.xgb_info <- caret::getModelInfo("xgbTree", regex = FALSE)[[1]]
XGB_COMPAT <- list(
  label      = "eXtreme Gradient Boosting (xgboost 3.x 호환 래퍼)",
  library    = "xgboost",
  type       = c("Classification", "Regression"),
  parameters = .xgb_info$parameters,
  grid       = .xgb_info$grid,
  loop       = NULL,
  fit = function(x, y, wts, param, lev, last, classProbs, ...) {
    x <- as.matrix(x); storage.mode(x) <- "double"
    if (is.factor(y)) {
      lv <- levels(y)
      if (length(lv) == 2) {
        dtr <- xgboost::xgb.DMatrix(x, label = as.numeric(y == lv[1]))        # caret 관례: 첫 수준 = 사건
        pr  <- list(objective = "binary:logistic", eval_metric = "logloss")
      } else {
        dtr <- xgboost::xgb.DMatrix(x, label = as.numeric(y) - 1)
        pr  <- list(objective = "multi:softprob", num_class = length(lv), eval_metric = "mlogloss")
      }
    } else {
      lv <- NULL
      dtr <- xgboost::xgb.DMatrix(x, label = y); pr <- list(objective = "reg:squarederror")
    }
    if (!is.null(wts)) xgboost::setinfo(dtr, "weight", wts)
    pr <- c(pr, list(eta = param$eta, max_depth = param$max_depth, gamma = param$gamma,
                     colsample_bytree = param$colsample_bytree, min_child_weight = param$min_child_weight,
                     subsample = param$subsample, nthread = 1))
    bst <- xgboost::xgb.train(params = pr, data = dtr, nrounds = param$nrounds, verbose = 0)
    list(booster = bst, lev = lv, feat = colnames(x))                          # ← 일반 리스트: caret 이 필드를 붙일 수 있다
  },
  predict = function(modelFit, newdata, submodels = NULL) {
    p <- predict(modelFit$booster, xgboost::xgb.DMatrix(as.matrix(newdata)))
    lv <- modelFit$lev
    if (is.null(lv)) return(as.numeric(p))
    if (length(lv) == 2) return(ifelse(as.numeric(p) >= 0.5, lv[1], lv[2]))
    m <- if (is.matrix(p)) p else matrix(p, ncol = length(lv), byrow = TRUE)
    lv[max.col(m, ties.method = "first")]
  },
  prob = function(modelFit, newdata, submodels = NULL) {
    p <- predict(modelFit$booster, xgboost::xgb.DMatrix(as.matrix(newdata)))
    lv <- modelFit$lev
    out <- if (length(lv) == 2) cbind(as.numeric(p), 1 - as.numeric(p)) else
      if (is.matrix(p)) p else matrix(p, ncol = length(lv), byrow = TRUE)
    colnames(out) <- lv
    as.data.frame(out)
  },
  predictors = function(x, ...) x$feat,
  varImp = function(object, ...) {
    imp <- as.data.frame(xgboost::xgb.importance(model = object$booster))
    out <- data.frame(Overall = imp$Gain, row.names = imp$Feature)
    miss <- setdiff(object$feat, rownames(out))
    if (length(miss)) out <- rbind(out, data.frame(Overall = rep(0, length(miss)), row.names = miss))
    out
  },
  levels = function(x) x$lev,
  tags   = .xgb_info$tags,
  sort   = .xgb_info$sort
)
## 자가 시험 — 작은 모의 자료로 caret::train 1회 (병렬 끔 · 격자 1행)
.xgb_ok <- tryCatch({
  set.seed(20261012)
  .lv0 <- if (exists("ml_dat") && is.factor(ml_dat$Group)) levels(ml_dat$Group) else c("Case", "Control")
  .td  <- data.frame(a = rnorm(80), b = rnorm(80), c = rnorm(80))
  .td$Group <- factor(ifelse(.td$a + rnorm(80, sd = 0.5) > 0, .lv0[1], .lv0[2]), levels = .lv0)
  .tf <- caret::train(Group ~ ., data = .td, method = XGB_COMPAT, metric = "ROC",
                      trControl = caret::trainControl(method = "cv", number = 2, classProbs = TRUE,
                                                      summaryFunction = caret::twoClassSummary, allowParallel = FALSE),
                      tuneGrid = data.frame(nrounds = 10, max_depth = 2, eta = 0.3, gamma = 0, colsample_bytree = 0.8,
                                            min_child_weight = 1, subsample = 1))
  .pp <- predict(.tf, .td, type = "prob")
  isTRUE(all(.lv0 %in% colnames(.pp))) && all(is.finite(.tf$results$ROC))
}, error = function(e) { message("   ⚠ [XGB-COMPAT] 자가 시험 실패: ", conditionMessage(e)); FALSE })
message(sprintf("   [XGB-COMPAT] xgboost %s · caret %s → %s", as.character(utils::packageVersion("xgboost")),
                as.character(utils::packageVersion("caret")),
                if (isTRUE(.xgb_ok)) "호환 래퍼 정상 — XGBoost 토너먼트 포함" else "자가 시험 실패 — XGBoost 를 이번 실행 목록에서 뺀다"))
clf_list <- c("SVM", "LDA", "RF", if (isTRUE(.xgb_ok)) "XGBoost", "NeuralNet", "NaiveBayes", "kNN", "GBM", "Ridge", "Lasso", "glmBoost", paste0("Enet [alpha=", seq(0.1, 0.9, 0.1), "]"))   # [XGB-COMPAT] 자가 시험 통과 시 XGBoost 포함 (개량5 와 같은 21개 분류기)
if(lgbm_avail) clf_list <- c(clf_list, "LightGBM")

combos <- data.frame(FS="None", Clf=clf_list, stringsAsFactors=F)
for(fs in fs_list) {
  for(clf in clf_list) {
    if(fs != clf) combos <- rbind(combos, data.frame(FS=fs, Clf=clf))
  }
}

# ==============================================================================
# 💡 [M3 Patch] Pipeline Spec Auto-Logger (논문 Table 인용용 수치 자동 추출)
# ==============================================================================
message("-> [M3 Audit Log] Verifying Pipeline Specification for Manuscript...")
try({
  .linear_n <- sum(c("LDA", "Ridge", "Lasso", "glmBoost", "plsRglm") %in% clf_list) +
    sum(grepl("Enet", clf_list))
  .tree_n   <- sum(c("RF", "XGBoost", "GBM", "LightGBM") %in% clf_list)
  .nonlin_n <- sum(c("SVM", "kNN", "NeuralNet", "NaiveBayes") %in% clf_list)
  .self_pairs <- length(fs_list) * length(clf_list) + length(clf_list) - nrow(combos)
  
  cat(sprintf(paste0(
    "\n==================== [Pipeline Spec Spec Check] ====================\n",
    "   - Feature Selection Methods (FS) : %d\n",
    "   - Base Classifiers (CLF)         : %d (Linear=%d, Tree=%d, Non-linear=%d)\n",
    "   - Total ML Base Models (Combos)  : %d  (Calculation: (%d FS + 1 None) x %d CLF - %d self-pairs)\n",
    "====================================================================\n\n"),
    length(fs_list), length(clf_list), .linear_n, .tree_n, .nonlin_n,
    nrow(combos), length(fs_list), length(clf_list), .self_pairs
  ))
})
# ==============================================================================

results_log <- data.frame(); feature_lists <- list(); top_model_objs <- list()
FIT_FAIL <- list(); N_AUC_LOW <- 0L   # [FIT-LOG 개량6]

cv_folds <- min(5, floor(min(table(ml_dat$Group))))

# 🚨 [FIX-CV] 환자 단위 그룹 교차 검증 (Patient-level Group K-Fold CV)
# 동일 환자의 복수 샘플이 분리되어 데이터 누수가 일어나는 것을 완벽 차단
set.seed(123)
# [FIX-CV-GUARD] NA 는 groupKFold 에서 단일 그룹으로 묶여 fold 를 붕괴시킨다
.pid_cv <- meta$PatientID[match(rownames(ml_dat), meta$Sample)]
if (anyNA(.pid_cv) || any(.pid_cv == "", na.rm = TRUE))
  stop(sprintf("[FATAL] PatientID 결측 %d개 — [FIX-PID] 블록 확인",
               sum(is.na(.pid_cv) | .pid_cv == "")))
message(sprintf("   [FIX-CV] 환자 %d명 / 샘플 %d개 · %d-fold",
                dplyr::n_distinct(.pid_cv), length(.pid_cv), cv_folds))
# [CV-STRAT 261031r] 환자 단위 fold 를 코호트 × 군 구성으로 층화한다 (구: caret::groupKFold — 환자만 묶고 무작위)
#   왜: P-R 은 코호트 안 원발 : 재발 = 1:1 로 맞췄다 (ALIGN-P 공통 규칙 → match). 무작위 환자 fold 는 학습 fold 의 코호트 안 비율을
#       흔들어, 코호트를 알아보는 분류기가 시험 fold 에서 거꾸로 틀린다 → CV AUC 가 아래로 치우친다
#       (모의 자료 귀무 AUC: 무작위 0.42 → 층화 0.49). N-P · N-R 은 fold 마다 코호트 구성이 고르게 된다.
#   층 = 코호트 × 환자가 가진 군 (원발 · 재발 짝 환자는 'Control+Case' 한 층) · 같은 환자는 같은 fold (누수 차단 유지)
.coh_cv <- if ("Cohort_ID" %in% colnames(meta)) as.character(meta$Cohort_ID[match(rownames(ml_dat), meta$Sample)]) else rep("all", nrow(ml_dat))
.coh_cv[is.na(.coh_cv)] <- "NA"
cv_index <- local({
  set.seed(123)
  y   <- as.character(ml_dat$Group)
  st  <- tapply(seq_along(.pid_cv), .pid_cv, function(i) paste(.coh_cv[i[1]], paste(sort(unique(y[i])), collapse = "+")))
  fp  <- stats::setNames(integer(length(st)), names(st))
  for (s in unique(st)) { p <- names(st)[st == s]; fp[p] <- rep(sample(cv_folds), length.out = length(p))[sample.int(length(p))] }
  f   <- fp[.pid_cv]
  idx <- lapply(seq_len(cv_folds), function(k) which(f != k))
  names(idx) <- sprintf("Fold%d", seq_len(cv_folds))
  idx
})
message(sprintf("   [CV-STRAT] 층 %d개 (코호트 × 군 구성) · fold 별 시험 표본: %s", length(unique(paste(.coh_cv, ml_dat$Group))),
                paste(vapply(cv_index, function(i) nrow(ml_dat) - length(i), 0L), collapse = " / ")))
message("   [FIX-CV] fold 별 학습 표본 수: ",
        paste(vapply(cv_index, length, 0L), collapse = " / "))

ctrl <- trainControl(
  method = "cv", 
  index = cv_index, # 무작위 number 대신 환자 단위 index 강제 할당
  classProbs = TRUE, 
  summaryFunction = twoClassSummary, 
  savePredictions = "final", 
  allowParallel = TRUE
)

complex_clfs <- c("RF", "XGBoost", "GBM", "LightGBM", "NeuralNet")

message(paste("... Running Base Models (Total Combinations:", nrow(combos), ") ..."))
pb <- txtProgressBar(min = 0, max = nrow(combos), style = 3)

for(i in 1:nrow(combos)) {
  fs_m <- combos$FS[i]; clf_m <- combos$Clf[i]
  combo_name <- ifelse(fs_m == "None", clf_m, paste0(fs_m, " + ", clf_m))
  total_complexity <- ifelse(fs_m == "None", 0, 1) + ifelse(clf_m %in% complex_clfs, 2, 1)
  
  if(fs_m != "None") { sel_feats <- run_fs(fs_m, ml_dat); if(length(sel_feats) < 2) sel_feats <- colnames(ml_dat)[1:5]; train_dat <- ml_dat[, c(sel_feats, "Group")]
  } else { sel_feats <- colnames(ml_dat)[-ncol(ml_dat)]; train_dat <- ml_dat }
  
  res <- run_clf(clf_m, train_dat, ctrl)
  if (is.null(res$model) || !is.na(res$err)) {   # [FIT-LOG 개량6] 적합 실패를 조용히 버리지 않고 기록
    FIT_FAIL[[length(FIT_FAIL) + 1]] <- data.frame(Model = combo_name, FS = fs_m, Clf = clf_m, N_features = length(sel_feats),
                                                   Reason = if (is.na(res$err)) "모델 객체 없음" else substr(res$err, 1, 200),
                                                   stringsAsFactors = FALSE)
  } else if (res$auc <= 0.5) N_AUC_LOW <- N_AUC_LOW + 1L
  if(!is.null(res$model) && res$auc > 0.5) {
    results_log <- rbind(results_log, data.frame(Model=combo_name, FS=fs_m, Clf=clf_m, AUC=res$auc, Sens=res$sens, Spec=res$spec, Complexity=total_complexity))
    if(res$auc > 0.75 || (res$auc > 0.6 && (clf_m %in% c("LDA", "Ridge", "Lasso", "glmBoost", "plsRglm") || grepl("Enet", clf_m)))) { top_model_objs[[combo_name]] <- res$model; feature_lists[[combo_name]] <- sel_feats }   # [LIN-CHAMP 261031r] 선형은 CV AUC > 0.6 부터 저장 — 신호가 중간인 트랙에서도 선형 앙상블 구성원이 남게
  }
  setTxtProgressBar(pb, i)
}
close(pb)
FIT_FAIL_DF <- dplyr::bind_rows(FIT_FAIL)   # [FIT-LOG 개량6]
message(sprintf("   [FIT-LOG] 기본 모델 %d개: 리더보드 %d · 적합 실패 %d · CV AUC ≤ 0.5 로 제외 %d",
                nrow(combos), nrow(results_log), nrow(FIT_FAIL_DF), N_AUC_LOW))
if (nrow(FIT_FAIL_DF)) {
  print(as.data.frame(FIT_FAIL_DF), row.names = FALSE)
  if (exists("tourn_dir")) try(write_xlsx(FIT_FAIL_DF, file.path(tourn_dir, "ML_Tournament_Fit_Failures.xlsx")), silent = TRUE)
}

message("\n=========================================================================")
message("### [PART 2] 12-Ensemble Generator & Precision Tie-Breaker ###")
message("=========================================================================")

if(nrow(results_log) >= 5) {
  results_log <- results_log %>% arrange(desc(AUC), desc(Sens), desc(Spec), Complexity)
  results_log <- results_log %>% 
    mutate(Family = case_when(
      Clf %in% c("RF", "XGBoost", "GBM", "LightGBM") ~ "Tree", 
      Clf %in% c("LDA", "Ridge", "Lasso", "glmBoost", "plsRglm") | grepl("Enet", Clf) ~ "Linear", 
      Clf %in% c("SVM", "kNN", "NeuralNet", "NaiveBayes") ~ "Non-linear", 
      TRUE ~ "Other"
    ))
  
  # [LIN-CHAMP 261031r] 앙상블 4종의 구성 · 챔피언 후보를 선형 기본 모델로 제한 (세 트랙 · 벤치마크 공통)
  #   근거: claude/AUDIT-OVERFIT-BATCH-CONTAM_261030.md · claude/RUN-15-Balance-Eval_261031.md
  #         P-R 에서 트리 계열만 리더보드 AUC 를 약 0.1 올렸고, 그 이득은 코호트 안 순열 · LOCO · 외부에서 사라졌다
  #         (XGBoost 코호트 안 순열 AUC 0.58–0.65 = 쏠림 학습). N-P · N-R 은 선형과 트리의 차이가 없다.
  #   리더보드에는 전 계열이 그대로 남는다 (비교 · Native Family 벤치마크용). 분류기 계열 = Clf 기준 (FS 와 무관)
  #   1_The_Elites        = 선형 상위 5
  #   2_Diverse_LinClf    = 선형 분류기 종류(LDA · Ridge · Lasso · glmBoost · Enet α 묶음)별 최고 — 최대 5
  #   3_FS_Diverse_Linear = 특징 선택법별 최고 선형 (FS ≠ None) — 상위 3
  #   4_Simplicity_Linear = 선형 최고 AUC 에서 0.01 안 · 특징 수가 가장 적은 3 (FS ≠ None)
  CHAMP_FAMILY <- "Linear"
  .lin_log <- results_log %>% dplyr::filter(Family %in% CHAMP_FAMILY, Model %in% names(top_model_objs))
  if (nrow(.lin_log) < 2) {
    warning(sprintf("[LIN-CHAMP] 저장된 선형 기본 모델이 %d개 — 앙상블 · 챔피언 후보를 전 계열로 되돌린다", nrow(.lin_log)))
    CHAMP_FAMILY <- unique(results_log$Family)
    .lin_log <- results_log %>% dplyr::filter(Model %in% names(top_model_objs))
  }
  .lin_log <- .lin_log %>%
    dplyr::mutate(Clf_Type = ifelse(grepl("^Enet", Clf), "Enet", Clf),
                  N_Feat   = vapply(Model, function(m) length(feature_lists[[m]]), 0L))
  .lin_max <- max(.lin_log$AUC, na.rm = TRUE)
  pool_elites     <- head(.lin_log$Model, 5)
  pool_diverse    <- .lin_log %>% dplyr::group_by(Clf_Type) %>% dplyr::slice_max(order_by = AUC, n = 1, with_ties = FALSE) %>%
    dplyr::ungroup() %>% dplyr::arrange(dplyr::desc(AUC)) %>% head(5) %>% dplyr::pull(Model)
  pool_fs_diverse <- .lin_log %>% dplyr::filter(FS != "None") %>% dplyr::group_by(FS) %>%
    dplyr::slice_max(order_by = AUC, n = 1, with_ties = FALSE) %>% dplyr::ungroup() %>%
    dplyr::arrange(dplyr::desc(AUC)) %>% head(3) %>% dplyr::pull(Model)
  pool_simple     <- .lin_log %>% dplyr::filter(FS != "None", AUC >= .lin_max - 0.01) %>%
    dplyr::arrange(N_Feat, dplyr::desc(AUC)) %>% head(3) %>% dplyr::pull(Model)
  if (length(pool_simple) < 2) pool_simple <- head(.lin_log$Model, 3)
  message(sprintf("   [LIN-CHAMP] 챔피언 후보 계열 %s · 저장된 기본 모델 %d개 | Elites %d · Diverse %d · FS %d · Simple %d",
                  paste(CHAMP_FAMILY, collapse = "/"), nrow(.lin_log), length(pool_elites), length(pool_diverse),
                  length(pool_fs_diverse), length(pool_simple)))
  
  extract_preds <- function(model_names) {
    p_df <- data.frame(matrix(ncol = length(model_names), nrow = nrow(ml_dat))); colnames(p_df) <- model_names; valid_names <- c()
    for(m_name in model_names) {
      if(!is.null(top_model_objs[[m_name]])) {
        try({ p <- predict(top_model_objs[[m_name]], ml_dat[, c(feature_lists[[m_name]], "Group")], type="prob")[, "Case"]; if(length(p) == nrow(ml_dat)) { p_df[[m_name]] <- p; valid_names <- c(valid_names, m_name) } }, silent=TRUE)
      }
    }
    return(p_df[, valid_names, drop=FALSE])
  }
  
  preds <- data.frame(obs = ml_dat$Group)
  
  get_ens_metrics <- function(scores, obs) {
    p_class <- factor(ifelse(scores > 0.5, "Case", "Control"), levels=c("Control", "Case"))
    cm <- confusionMatrix(p_class, obs)
    list(sens = as.numeric(cm$byClass["Sensitivity"]), spec = as.numeric(cm$byClass["Specificity"]))
  }
  
  run_all_ensembles <- function(pool_names, base_name) {
    p_df <- extract_preds(pool_names)
    valid_names <- colnames(p_df)
    
    if(length(valid_names) >= 2) {
      score_simp <- rowMeans(p_df, na.rm=TRUE); auc_simp <- as.numeric(auc(roc(preds$obs, score_simp, quiet=TRUE)))
      m_simp <- get_ens_metrics(score_simp, preds$obs)
      results_log <<- rbind(results_log, data.frame(Model=paste0(base_name, "_SoftSimple]"), FS="Ensemble", Clf="Soft_Simple", AUC=auc_simp, Sens=m_simp$sens, Spec=m_simp$spec, Complexity=10, Family="Ensemble"))
      feature_lists[[paste0(base_name, "_SoftSimple]")]] <<- unique(unlist(feature_lists[valid_names]))
      
      aucs <- sapply(valid_names, function(m) results_log$AUC[results_log$Model == m][1]); weights <- aucs / sum(aucs); score_wt <- as.numeric(as.matrix(p_df) %*% weights)
      auc_wt <- as.numeric(auc(roc(preds$obs, score_wt, quiet=TRUE)))
      m_wt <- get_ens_metrics(score_wt, preds$obs)
      results_log <<- rbind(results_log, data.frame(Model=paste0(base_name, "_SoftWeight]"), FS="Ensemble", Clf="Soft_Weighted", AUC=auc_wt, Sens=m_wt$sens, Spec=m_wt$spec, Complexity=15, Family="Ensemble"))
      feature_lists[[paste0(base_name, "_SoftWeight]")]] <<- unique(unlist(feature_lists[valid_names]))
      
      votes <- p_df > 0.5; score_hard <- rowMeans(votes, na.rm=TRUE); auc_hard <- as.numeric(auc(roc(preds$obs, score_hard, quiet=TRUE)))
      m_hard <- get_ens_metrics(score_hard, preds$obs)
      results_log <<- rbind(results_log, data.frame(Model=paste0(base_name, "_HardVote]"), FS="Ensemble", Clf="Hard_Voting", AUC=auc_hard, Sens=m_hard$sens, Spec=m_hard$spec, Complexity=5, Family="Ensemble"))
      feature_lists[[paste0(base_name, "_HardVote]")]] <<- unique(unlist(feature_lists[valid_names]))
    }
  }
  
  message("   ... Building 12 Multi-Flavor Ensembles ...")
  run_all_ensembles(pool_elites, "Ens [1_The_Elites")
  run_all_ensembles(pool_diverse, "Ens [2_Diverse_LinClf")
  run_all_ensembles(pool_fs_diverse, "Ens [3_FS_Diverse_Linear")
  run_all_ensembles(pool_simple, "Ens [4_Simplicity_Linear")
  
  results_log <- results_log %>%
    mutate(
      Sens = ifelse(is.na(Sens), 0, Sens), Spec = ifelse(is.na(Spec), 0, Spec),
      Complexity = ifelse(is.na(Complexity), 999, Complexity),
      Ens_Tier = case_when(grepl("1_The_Elites", Model) ~ 1, grepl("2_Diverse", Model) ~ 2, grepl("3_FS", Model) ~ 3, grepl("4_Simplicity", Model) ~ 4, TRUE ~ 99),
      Vote_Rank = case_when(grepl("SoftWeight", Model) ~ 1, grepl("SoftSimple", Model) ~ 2, grepl("HardVote", Model) ~ 3, TRUE ~ 99)
    ) %>%
    arrange(desc(AUC), desc(Sens), desc(Spec), Ens_Tier, Vote_Rank, Complexity) %>%
    dplyr::select(-Ens_Tier, -Vote_Rank) 
  
  het_models <- results_log %>% filter(Family %in% c("Tree", "Linear", "Non-linear")) %>% group_by(Family) %>% slice_max(order_by = AUC, n = 1, with_ties = FALSE)
}

# ══════════════════════════════════════════════════════════════════════════
# [LB-OOF 261031r] 리더보드 AUC 의 근거를 열로 남긴다 — 챔피언 선정 규칙 · 마커 목록은 그대로
#   AUC (기본 모델) = 환자 단위 CV 의 fold 평균 ROC (튜닝 격자 최댓값) · 특징은 TRAIN 전체에서 미리 골랐다
#   AUC (앙상블)    = 학습 표본 재예측 (재대입) — 같은 표에서 비교하면 앙상블이 늘 이긴다. 성능 근거가 아니다
#   AUC_OOF         = 같은 fold 의 OOF 예측을 모아 다시 잰 값 (기본 모델 = 최적 튜닝의 OOF · 앙상블 = 구성원 OOF 를 같은 투표로)
#   AUC_OOF_Within  = 같은 OOF 를 두 군을 모두 가진 코호트 안에서만 잰 AUC (쌍 수 가중) — 코호트 구성으로 얻는 몫을 뺀 값
#                     (N-P · N-R 은 정상 · 재발이 일부 코호트에만 있어 통합 AUC 에 이 몫이 들어간다 · P-R 은 코호트 안 1:1)
#   누수 없는 성능은 PART 4.11 (fold 안 DEG → 특징 선택 → 분류기) · 4.5 LOCO · 외부 잠금 검증
# ══════════════════════════════════════════════════════════════════════════
tryCatch({
  .lbo_obs <- factor(as.character(ml_dat$Group), levels = c("Control", "Case"))
  .lbo_base <- function(m) {                              # caret savePredictions = "final" → 최적 튜닝의 OOF
    f <- top_model_objs[[m]]
    if (is.null(f) || is.null(f$pred) || !NROW(f$pred) || !"Case" %in% names(f$pred)) return(NULL)
    pr <- f$pred
    if (!is.null(f$bestTune)) for (.bn in names(f$bestTune))
      if (.bn %in% names(pr)) pr <- pr[pr[[.bn]] == f$bestTune[[.bn]], , drop = FALSE]
    v <- rep(NA_real_, nrow(ml_dat)); v[pr$rowIndex] <- pr$Case
    if (sum(!is.na(v)) < 0.9 * nrow(ml_dat)) return(NULL)
    v
  }
  .lbo_auc <- function(s) {
    ok <- !is.na(s)
    if (sum(ok) < 10 || length(unique(.lbo_obs[ok])) < 2) return(NA_real_)
    as.numeric(pROC::auc(pROC::roc(.lbo_obs[ok], s[ok], levels = c("Control", "Case"), direction = "<", quiet = TRUE)))
  }
  .lbo_pool <- function(nm) {
    if (grepl("1_The_Elites", nm)) get0("pool_elites", ifnotfound = character())
    else if (grepl("2_Diverse_LinClf", nm)) get0("pool_diverse", ifnotfound = character())
    else if (grepl("3_FS_Diverse_Linear", nm)) get0("pool_fs_diverse", ifnotfound = character())
    else if (grepl("4_Simplicity_Linear", nm)) get0("pool_simple", ifnotfound = character())
    else character()
  }
  .lbo_coh <- if ("Cohort_ID" %in% colnames(meta)) as.character(meta$Cohort_ID[match(rownames(ml_dat), meta$Sample)]) else rep("all", nrow(ml_dat))
  .lbo_within <- function(s) {                            # 두 군을 모두 가진 코호트 안 AUC 를 (사례 × 대조) 쌍 수로 가중 평균
    a <- 0; w <- 0
    for (cc in unique(.lbo_coh[!is.na(.lbo_coh)])) {
      i <- which(.lbo_coh == cc & !is.na(s)); y <- .lbo_obs[i]
      if (sum(y == "Case") < 2 || sum(y == "Control") < 2) next
      wi <- sum(y == "Case") * sum(y == "Control")
      a <- a + wi * as.numeric(pROC::auc(pROC::roc(y, s[i], levels = c("Control", "Case"), direction = "<", quiet = TRUE)))
      w <- w + wi
    }
    if (w == 0) NA_real_ else a / w
  }
  .lbo_oof <- lapply(stats::setNames(nm = names(top_model_objs)), .lbo_base)
  .lbo_score <- function(i) {
    nm <- results_log$Model[i]
    if (results_log$FS[i] != "Ensemble") return(.lbo_oof[[nm]])
    mem <- intersect(.lbo_pool(nm), names(.lbo_oof)); mem <- mem[!vapply(.lbo_oof[mem], is.null, TRUE)]
    if (length(mem) < 2) return(NULL)
    P <- do.call(cbind, .lbo_oof[mem])
    if (grepl("SoftWeight", nm)) {
      w <- results_log$AUC[match(mem, results_log$Model)]; w[!is.finite(w) | w <= 0] <- 1
      as.numeric(P %*% (w / sum(w)))
    } else if (grepl("HardVote", nm)) rowMeans(P > 0.5) else rowMeans(P)
  }
  .lbo_S <- lapply(seq_len(nrow(results_log)), .lbo_score)
  results_log$AUC_OOF        <- round(vapply(.lbo_S, function(s) if (is.null(s)) NA_real_ else .lbo_auc(s), 0), 4)
  results_log$AUC_OOF_Within <- round(vapply(.lbo_S, function(s) if (is.null(s)) NA_real_ else .lbo_within(s), 0), 4)
  results_log$AUC_Basis <- ifelse(results_log$FS == "Ensemble",
                                  "재대입 (학습 표본 재예측) — 성능 근거 아님 · AUC_OOF 참조",
                                  "환자 단위 CV fold 평균 · 튜닝 격자 최댓값 · 특징 사전선택")
  .lbo_e <- results_log[results_log$FS == "Ensemble", , drop = FALSE]
  if (nrow(.lbo_e))
    message(sprintf("   [LB-OOF] 앙상블 AUC 재대입 → OOF (코호트 안): %s",
                    paste(sprintf("%s %.3f→%s (%s)", sub("^Ens \\[", "", sub("\\]$", "", .lbo_e$Model)), .lbo_e$AUC,
                                  ifelse(is.na(.lbo_e$AUC_OOF), "NA", sprintf("%.3f", .lbo_e$AUC_OOF)),
                                  ifelse(is.na(.lbo_e$AUC_OOF_Within), "NA", sprintf("%.3f", .lbo_e$AUC_OOF_Within))), collapse = " | ")))
}, error = function(e) message("   ⚠️ [LB-OOF] 리더보드 OOF 열 계산 실패 (리더보드는 그대로): ", e$message))
write_xlsx(results_log, file.path(tourn_dir, "ML_Tournament_Leaderboard_Full.xlsx"))

# 🏆 최우수 마커 선정 및 Flagging ( [NEW] Survival & Paradox Filter 내장)
if(nrow(results_log) > 0) {
  # [LIN-CHAMP 261031r] 챔피언 = 선형 기본 모델 또는 선형 구성 앙상블 중 리더보드 1위 (정렬 규칙은 그대로)
  .champ_ok <- if ("Family" %in% colnames(results_log))
    results_log$Family %in% c(get0("CHAMP_FAMILY", ifnotfound = "Linear"), "Ensemble") else rep(TRUE, nrow(results_log))
  final_model_name <- if (any(.champ_ok)) results_log$Model[which(.champ_ok)[1]] else results_log$Model[1]
  message(sprintf("   [LIN-CHAMP] 챔피언 %s | 리더보드 전체 1위 %s (%s)", final_model_name, results_log$Model[1],
                  if ("Family" %in% colnames(results_log)) results_log$Family[1] else "?"))
  raw_final_genes <- unique(feature_lists[[final_model_name]])
} else {
  final_model_name <- "Fallback_Model"
  raw_final_genes <- NULL
}

# 유전자가 비어있거나 NA뿐일 경우 대비 완벽 방어
if(is.null(raw_final_genes) || length(raw_final_genes) < 2) {
  raw_final_genes <- unique(unlist(feature_lists))
}
raw_final_genes <- raw_final_genes[!is.na(raw_final_genes)] # NA 제거
if(length(raw_final_genes) < 2) {
  raw_final_genes <- head(final_ml_pool_safe, 10) # 최후의 수단으로 10개 강제 추출
}
# ══════════════════════════════════════════════════════════════════════════
# [FIX-GK-ORDER 개량6] Gatekeeper 입력 20개를 'RF 중요도 계산 뒤'에 고른다
#   개량5 까지: head(raw_final_genes, 20) 를 RF 보다 먼저 해서, 챔피언 유전자 목록의 '앞 20개'
#              (DEG 풀 순서 = UP 의 logFC 큰 순)만 RF 에 들어갔다 → 21번째 이후 유전자는 RF 중요도와
#              상관없이 Gatekeeper(Cox) 로 갈 수 없었다 ('RF-Ranked Winners' 라는 설명과 실제 동작이 달랐음).
#   개량6     : 챔피언 유전자 전부로 RF 중요도(Gini)를 계산하고 상위 GK_INPUT_N 개를 Gatekeeper 로 보낸다.
#               발현 행렬 이름과 다른 유전자(make.names 로 바뀐 하이픈 이름 등)는 Cox 단계에서 조용히 빠지던 것을
#               여기서 미리 빼고 이름을 로그에 남긴다. 유전자가 200개 이하면 RF 설정은 개량5 와 같다(importance = TRUE).
# ══════════════════════════════════════════════════════════════════════════
GK_INPUT_N <- Inf   # [GK-NOCAP 261012b] 상한 없음 — 챔피언 유전자 전부가 Gatekeeper(Cox · BH · Paradox)를 거친다 · 숫자를 넣으면 RF 상위 N개만
# [FIX-GK-NAMEMAP 261017f] 이름 확인은 원래 심볼로 한다. RF 는 아래에서 안전 이름(ml_dat 열)으로 계산하고, Cox 직전에 원래 심볼로 바꾼다.
#   구(개량6): 안전 이름(HLA.DQA1)을 발현 행렬의 원래 심볼(HLA-DQA1)과 그대로 비교 → 하이픈 유전자를 'Cox 불가'로 제외했다.
if (!exists("ML_SAFE2ORIG")) ML_SAFE2ORIG <- stats::setNames(rownames(expr), make.names(rownames(expr), unique = TRUE))   # 부분 실행 대비 (A1 과 같은 규칙)
.gk_sym <- unname(ML_SAFE2ORIG[raw_final_genes])
.gk_sym[is.na(.gk_sym)] <- raw_final_genes[is.na(.gk_sym)]
.gk_ren <- which(.gk_sym != raw_final_genes)
if (length(.gk_ren)) message(sprintf("   -> [FIX-GK-NAMEMAP] 안전 이름 → 원래 심볼 %d개: %s", length(.gk_ren),
                                     paste(head(paste0(raw_final_genes[.gk_ren], "→", .gk_sym[.gk_ren]), 15), collapse = ", ")))
.gk_name_off <- raw_final_genes[!(.gk_sym %in% rownames(expr))]
if (length(.gk_name_off) && length(setdiff(raw_final_genes, .gk_name_off)) >= 2) {
  message(sprintf("   -> [FIX-GK-NAMEMAP] 원래 심볼로도 발현 행렬에 없어 Cox 불가 %d개 제외: %s", length(.gk_name_off),
                  paste(head(.gk_name_off, 15), collapse = ", ")))
  raw_final_genes <- setdiff(raw_final_genes, .gk_name_off)
}
.gk_pool <- raw_final_genes
message(sprintf("   -> [FIX-GK-ORDER] 챔피언 유전자 %d개 전부로 RF 중요도 계산 → %s Gatekeeper 로 (개량5: 앞 20개만 RF)",
                length(.gk_pool), if (is.finite(GK_INPUT_N)) sprintf("상위 %d개를", as.integer(GK_INPUT_N)) else "전부"))

message("\n   -> 🌲 [NEW Step] Calculating Pre-Filter RF Importance for 1st ML Winners...")

# 1. 1차 ML 통과 유전자만으로 구성된 임시 데이터셋 생성
tmp_rf_dat <- ml_dat[, c(raw_final_genes, "Group")]

# 2. 강력한 Surrogate RF 모델 구동 (단일 클래스 에러 방지)
set.seed(123)
fit_pre_rf <- tryCatch(
  if(length(unique(tmp_rf_dat$Group)) > 1) {
    randomForest(Group ~ ., data = tmp_rf_dat, ntree = 500, importance = (length(.gk_pool) <= 200))   # [FIX-GK-ORDER] 200개 초과면 순열 중요도 생략 (Gini 만 씀 · 속도)
  } else {
    NULL # Normal이 없고 Primary만 있으면 모델 학습 불가능 -> 패스
  },
  error = function(e) NULL
)

if(!is.null(fit_pre_rf)) {
  # 3. MeanDecreaseGini 추출 및 내림차순 정렬
  rf_imp_raw <- randomForest::importance(fit_pre_rf)
  rf_imp_df <- data.frame(Gene = rownames(rf_imp_raw), 
                          RF_Importance = rf_imp_raw[, "MeanDecreaseGini"]) %>%
    arrange(desc(RF_Importance))
  
  # 4. [핵심] raw_final_genes를 RF 중요도 순서대로 완전히 덮어쓰기
  rf_imp_df$Rank <- seq_len(nrow(rf_imp_df)); rf_imp_df$To_Gatekeeper <- rf_imp_df$Rank <= GK_INPUT_N   # [FIX-GK-ORDER]
  raw_final_genes <- head(rf_imp_df$Gene, GK_INPUT_N)
  
  # 증빙용 엑셀 저장
  rf_imp_df$Symbol <- unname(ML_SAFE2ORIG[rf_imp_df$Gene])   # [FIX-GK-NAMEMAP 261017f] 보고용 원래 심볼 열 (Gene 열은 ml_dat 안전 이름 그대로)
  write_xlsx(rf_imp_df, file.path(tourn_dir, "00_Pre_Filter_RF_Importance_Ranking.xlsx"))
  message("   -> ✅ RF Importance calculated. Genes successfully reordered by Gini Score.")
} else {
  message("   -> ⚠️ Surrogate RF failed (likely single class). Proceeding with raw ensemble order.")
  raw_final_genes <- head(raw_final_genes, GK_INPUT_N)   # [FIX-GK-ORDER] RF 가 실패하면 개량5 와 같은 동작
}

# [FIX-GK-NAMEMAP 261017f] 여기부터 원래 심볼 — Cox(expr 행) · logFC(deg_res) · Paradox · BPWV · 마스터 랭킹이 모두 원래 심볼을 쓴다
.gk_s <- unname(ML_SAFE2ORIG[raw_final_genes])
raw_final_genes <- ifelse(is.na(.gk_s), raw_final_genes, .gk_s)
message("   -> 🔍 [Gatekeeper] Applying Paradox Filter to RF-Ranked Winners...")

if(!requireNamespace("survival", quietly=TRUE)) install.packages("survival")
library(survival)

# Primary 환자의 생존 데이터 준비
pri_surv_ml <- meta %>% filter(Group == "Recurrence", !is.na(OS_Time), as.numeric(OS_Time) > 0, !is.na(OS_Status)) %>%
  mutate(OS_Time = as.numeric(as.character(OS_Time)), OS_Status = as.numeric(as.character(OS_Status)))

# =====================================================================
# [P-08] Cox 진입 게이트 (사전 확정 임계값)
# =====================================================================
COX_MIN_EVENTS  <- 20
COX_MIN_SAMPLES <- 100

.n_evt <- sum(pri_surv_ml$OS_Status == 1, na.rm = TRUE)
message(sprintf("   -> [COX] usable samples = %d, events = %d", nrow(pri_surv_ml), .n_evt))

if (.n_evt < COX_MIN_EVENTS || nrow(pri_surv_ml) < COX_MIN_SAMPLES) {
  stop(sprintf(
    "[FATAL] Cox 진입 조건 미달. events=%d (>=%d 필요), samples=%d (>=%d 필요).\n  이 암종은 P-R/예후 트랙에서 제외하거나 코호트를 보강하십시오.",
    .n_evt, COX_MIN_EVENTS, nrow(pri_surv_ml), COX_MIN_SAMPLES))
}

surv_check_list <- list()

# RF 랭킹이 적용된 순서대로 즉석 Cox 검사
for(g in raw_final_genes) {
  try({
    # DEG 결과에 없는 폴백 유전자일 경우를 위한 에러 방지
    if(g %in% deg_res$Gene) {
      lfc <- deg_res$logFC[deg_res$Gene == g][1]
    } else {
      lfc <- 0 
    }
    
    sdf <- pri_surv_ml %>% mutate(Expr = as.numeric(expr[g, Sample]))
    fit_cox <- coxph(Surv(OS_Time, OS_Status) ~ Expr, data=sdf)
    s_cox <- summary(fit_cox)
    hr <- s_cox$coefficients[1, 2]
    pval <- s_cox$coefficients[1, 5]
    
    # 모순(Paradox) 판별: 발현과 위험도의 부호 충돌 여부
    is_paradox <- (lfc > 0 & hr < 1) | (lfc < 0 & hr > 1)
    
    surv_check_list[[g]] <- data.frame(Gene=g, logFC=lfc, HR=hr, P_Value=pval, Is_Paradox=is_paradox)
  }, silent=TRUE)
}
surv_check_df <- bind_rows(surv_check_list)

# =====================================================================
# [P-05] Cox 다중검정 BH 보정
# DEG는 이미 BH를 적용하는데 Gatekeeper Cox만 raw p를 쓰고 있었음.
# m = 이 루프에서 실제로 Cox가 성공한 유전자 수 (사전 확정, 사후 변경 금지)
#
# 단서: Gatekeeper 진입 유전자는 1차 ML이 선별한 집합이라 무작위 표본이
# 아니다. p값 분포가 작은 쪽으로 쏠려 있어 FDR 해석이 엄밀하게는
# 성립하지 않는다. 논문에는 "선별된 후보군 내에서 BH를 적용했다"로
# 범위를 명시한다.
# =====================================================================
if (nrow(surv_check_df) > 0) {
  surv_check_df$Cox_adjP <- p.adjust(surv_check_df$P_Value, method = "BH")
  surv_check_df$BH_m     <- nrow(surv_check_df)
  surv_check_df$Is_Sig   <- surv_check_df$Cox_adjP < 0.05
  message(sprintf("   -> [BH] m=%d, raw p<0.05: %d → BH adj.p<0.05: %d",
                  nrow(surv_check_df),
                  sum(surv_check_df$P_Value < 0.05, na.rm=TRUE),
                  sum(surv_check_df$Is_Sig, na.rm=TRUE)))
}

# ══════════════════════════════════════════════════════════════════════════
# [OS-REC-SENS 개량6] 재발 생존 시계 민감도 — Gatekeeper 후보 전부 (선택에는 쓰지 않음 · 보고용)
#   주분석 = 재발 기준으로 통일한 OS (위 Cox 와 같음) · 비교 = ① CGGA 만 (재발 수술 기준 그대로)
#   ② 코호트 층화 Cox (strata(Cohort_ID)) ③ 개량5 식 (TCGA·CPTAC 를 첫 진단 기준 그대로)
# ══════════════════════════════════════════════════════════════════════════
OS_REC_SENS <- tryCatch({
  .rs <- meta %>% filter(Group == "Recurrence") %>%
    mutate(OS_Time   = suppressWarnings(as.numeric(as.character(OS_Time))),
           OS_Status = suppressWarnings(as.numeric(as.character(OS_Status))),
           OS_dx     = if ("OS_Time_dx" %in% colnames(.)) suppressWarnings(as.numeric(as.character(OS_Time_dx))) else NA_real_,
           OS_v5     = ifelse(is.finite(OS_dx), OS_dx, OS_Time))
  .cx <- function(d, tcol, g, strat = FALSE) {
    d <- d[is.finite(d[[tcol]]) & d[[tcol]] > 0 & d$OS_Status %in% c(0, 1), , drop = FALSE]
    out <- c(HR = NA_real_, P = NA_real_)
    if (nrow(d) < 10 || sum(d$OS_Status == 1) < 5 || !g %in% rownames(expr)) return(out)
    d$Expr <- as.numeric(expr[g, d$Sample]); d$Tm <- d[[tcol]]
    f <- tryCatch(if (strat) coxph(Surv(Tm, OS_Status) ~ Expr + strata(Cohort_ID), data = d)
                  else coxph(Surv(Tm, OS_Status) ~ Expr, data = d), error = function(e) NULL)
    if (is.null(f)) return(out)
    s <- summary(f)$coefficients
    c(HR = unname(s[1, 2]), P = unname(s[1, 5]))
  }
  .cg <- .rs %>% filter(grepl("^cgga", Cohort_ID))
  .nset <- function(d, tcol) { ok <- is.finite(d[[tcol]]) & d[[tcol]] > 0 & d$OS_Status %in% c(0, 1); c(N = sum(ok), Events = sum(ok & d$OS_Status == 1)) }
  .sets <- data.frame(Set = c("main: 재발 기준 통일", "CGGA only", "strata(Cohort_ID)", "개량5 식: TCGA·CPTAC 첫 진단 기준"),
                      rbind(.nset(.rs, "OS_Time"), .nset(.cg, "OS_Time"), .nset(.rs, "OS_Time"), .nset(.rs, "OS_v5")), check.names = FALSE)
  .tab <- do.call(rbind, lapply(surv_check_df$Gene, function(g) {
    m0 <- .cx(.rs, "OS_Time", g); m1 <- .cx(.cg, "OS_Time", g); m2 <- .cx(.rs, "OS_Time", g, strat = TRUE); m3 <- .cx(.rs, "OS_v5", g)
    data.frame(Gene = g, HR_main = m0[["HR"]], P_main = m0[["P"]], HR_CGGA_only = m1[["HR"]], P_CGGA_only = m1[["P"]],
               HR_strata = m2[["HR"]], P_strata = m2[["P"]], HR_v5_dx = m3[["HR"]], P_v5_dx = m3[["P"]], stringsAsFactors = FALSE)
  }))
  .tab <- .tab %>% left_join(surv_check_df %>% dplyr::select(Gene, logFC, Cox_adjP, Is_Paradox), by = "Gene") %>%
    mutate(Same_direction = sign(log(HR_main)) == sign(log(HR_CGGA_only)) & sign(log(HR_main)) == sign(log(HR_strata)))
  message(sprintf("   -> [OS-REC-SENS] 후보 %d개 · HR 방향 일치(주분석·CGGA만·층화) %d · p<0.05: 주분석 %d · CGGA만 %d · 층화 %d · 개량5식 %d",
                  nrow(.tab), sum(.tab$Same_direction, na.rm = TRUE), sum(.tab$P_main < 0.05, na.rm = TRUE),
                  sum(.tab$P_CGGA_only < 0.05, na.rm = TRUE), sum(.tab$P_strata < 0.05, na.rm = TRUE), sum(.tab$P_v5_dx < 0.05, na.rm = TRUE)))
  print(.sets, row.names = FALSE)
  try(write_xlsx(list(Sensitivity = .tab, Sets = .sets), file.path(tourn_dir, "00_OS_REC_Sensitivity_Gatekeeper.xlsx")), silent = TRUE)
  .tab
}, error = function(e) { message("   ⚠ [OS-REC-SENS] 실패 (선택에는 영향 없음): ", conditionMessage(e)); NULL })
# =====================================================================
# [P-06] Cox 전면 실패 시 명시적 중단
#
# 기존 동작: P_Value=1, HR=1로 강제 통과 → Y_meta가 상수 →
#            하류 가드가 "균등 가중치"로 넘김 → 결과 파일은 정상 생성되지만
#            내용물은 BPWV가 아니라 단순 평균. 로그를 안 보면 구분 불가.
#
# pan-cancer에서는 생존 데이터가 부실한 암종에서 조용히 발동할 수 있으므로
# 중단시킨다.
# =====================================================================
if(nrow(surv_check_df) == 0 || !"Is_Sig" %in% colnames(surv_check_df)) {
  stop(paste0(
    "[FATAL] Cox 검증 전면 실패. 생존 데이터를 확인하십시오.\n",
    "  - 사용 가능 샘플: ", nrow(pri_surv_ml), "\n",
    "  - OS event 수: ", sum(pri_surv_ml$OS_Status == 1, na.rm=TRUE), "\n",
    "  이 상태로 진행하면 BPWV가 균등 가중치로 무력화됩니다."
  ))
}

# --- [PATCH 1] 탈락 사유 세분화 (시각화 라벨링을 위한 사전 계산) ---
# 1. 생물학적 모순(Paradox)으로 인한 탈락자 수
n_paradox <- sum(surv_check_df$Is_Paradox == TRUE)

# 2. 모순은 아니지만 P값이 0.05 이상이라 탈락한 수 (중복 카운트 방지)
n_not_sig <- sum(surv_check_df$Is_Sig == FALSE & surv_check_df$Is_Paradox == FALSE)

# 3. 총 탈락자 수 (3 + 3 = 6)
total_dropped <- n_paradox + n_not_sig

# 3. 엄격한 필터링 적용 (P < 0.05 이면서 모순이 없는 유전자만 생존)
clean_genes_df <- surv_check_df %>% filter(Is_Sig == TRUE, Is_Paradox == FALSE)

# =====================================================================
# [P-07] Gatekeeper 완화 분기 명시화
# 완화가 발동하면 그 사실이 결과 파일에 남아야 한다.
# 조용히 통과하면 "Gatekeeper를 적용했다"는 서술이 사실과 달라진다.
# =====================================================================
gatekeeper_mode <- "STRICT"

if(nrow(clean_genes_df) < 2) {
  gatekeeper_mode <- "RELAXED_PVALUE"
  message("   ⚠️ [GATE] Strict filter left < 2 genes. Relaxing P-value, keeping Paradox rule.")
  message("   ⚠️ [GATE] 이 실행의 Gatekeeper는 예후 유의성 조건 없이 Paradox만 적용됨.")
  clean_genes_df <- surv_check_df %>% filter(Is_Paradox == FALSE)
}
if(nrow(clean_genes_df) < 2) {
  gatekeeper_mode <- "DISABLED"
  message("   🚨 [GATE] Paradox filter removed almost everything. Reverting to RF Ranked genes.")
  message("   🚨 [GATE] 이 실행에는 Gatekeeper가 사실상 적용되지 않음. 결과 해석 주의.")
  clean_genes_df <- surv_check_df 
}
message(sprintf("   -> [GATE] mode = %s", gatekeeper_mode))

# 🚨 [가장 중요한 에러 방어 로직] RF 랭킹 순서 강제 복원 및 유지 
# (dplyr::filter 후 데이터프레임의 행 순서가 틀어지는 현상 방지)
clean_genes_df <- clean_genes_df %>%
  mutate(Gene = factor(Gene, levels = raw_final_genes)) %>%
  arrange(Gene) %>%
  mutate(Gene = as.character(Gene))

final_genes <- clean_genes_df$Gene
message(paste("   -> 🎯 Clean Genes after Filter:", length(final_genes), "passed. (Maintained RF Rank Order)"))

# 4. 필터링된 유전자로 ML 리스트 업데이트
# [FIX-GK-NAMEMAP 261017f] feature_lists 는 ml_dat 열 이름(안전 이름) 공간을 유지한다 — 하류의 ml_dat[, feature_lists[[m]]] ·
#   ml_dat[, c(pool_genes, "Group")] 가 하이픈 유전자에서 'undefined columns' 로 멈추지 않게. (final_genes 는 원래 심볼)
.gk_i <- match(final_genes, ML_SAFE2ORIG)
feature_lists[[final_model_name]] <- ifelse(is.na(.gk_i), final_genes, names(ML_SAFE2ORIG)[.gk_i])

# 플래그 매핑 및 엑셀 저장
final_marker_flags <- data.frame(Gene = final_genes) %>%
  left_join(surv_check_df %>% dplyr::select(Gene, HR, P_Value), by="Gene") %>% 
  mutate(Marker_Type = "DEG_Passed")   # v34.0: 모든 마커가 DEG 통계 기준으로 진입

write_xlsx(list("Clean_Biomarkers"   = final_marker_flags,
                "Raw_Survival_Check" = surv_check_df,
                "Gate_Meta"          = data.frame(
                  Track           = "N-R",
                  Gatekeeper_Mode = gatekeeper_mode,
                  N_Input         = length(raw_final_genes),
                  N_Cox_Success   = nrow(surv_check_df),
                  BH_m            = if("BH_m" %in% colnames(surv_check_df)) surv_check_df$BH_m[1] else NA,
                  N_Paradox       = sum(surv_check_df$Is_Paradox, na.rm=TRUE),
                  N_Passed        = length(final_genes),
                  stringsAsFactors = FALSE
                )),
           file.path(tourn_dir, "Final_Consensus_Biomarkers_Flagged.xlsx"))

message(paste("   -> 🏆 Grand Champion (Pre-Ranked & Cleaned) is ready for the 2nd tier!"))

#  [복구됨] ML Tournament Leaderboard 시각화 저장
plot_dat <- results_log %>% head(30) %>% mutate(Is_Ensemble = ifelse(grepl("Ens \\[", Model), "Ensemble Model", "Single Model"))
p_rank <- ggplot(plot_dat, aes(x = reorder(Model, AUC), y = AUC, fill = Is_Ensemble)) + geom_bar(stat = "identity", width = 0.7) + coord_flip() + scale_fill_manual(values = c("Ensemble Model"="#E41A1C", "Single Model"="#4981BF")) + geom_text(aes(label = round(AUC, 3)), hjust = -0.2, size = 3.5) + theme_bw() + labs(title = "Ultimate ML Leaderboard", subtitle = "Comparing 12 Ensembles vs Base Models", x = "Model / Combination", y = "AUC Score") + theme(axis.text.y = element_text(size = 9), legend.position="bottom") + ylim(0, 1.1)
ggsave(file.path(tourn_dir, "ML_Tournament_Leaderboard_Plot.jpg"), p_rank, width = 11, height = 9)

### ======================================================================================= ###
### [Add-on Patch] Ensemble Voting Method Comparison (Excel & Dotplot)
### ======================================================================================= ###

### ======================================================================================= ###
### [PART 2.5 · 2ND-TIER 261026q] 2차 단계: 티어 리스트(S · R · C) + 궤적 주석 + 궤적–예후 연관 (순위 재정렬 없음)
### [설계 계승] BPWV 궤적 19 수식(권중 님 원설계 · Claude · Gemini 보강) → 주석 · 연관 분석 특성으로 존치
### [재정의] 순위 = 사전 지정 티어 규칙 · 근거 claude/RESULT-BPWV-v2-eval_261026.md · 명세 claude/SPEC-2ndTier-TierList_261026.md
### ======================================================================================= ###

message("\n=========================================================================")
message("### [PART 2.5 · 2ND-TIER 261026q] Tier list (S/R/C) + trajectory annotation ###")
message("=========================================================================")

if(length(final_genes) >= 2) {
  
  if(length(final_genes) >= 2) {
    # ════════════════════════════════════════════════════════════════════════════════════════════════
    # [2ND-TIER 261026q] 2차 단계 = 티어 리스트(S · R · C) + 궤적 주석 + 궤적–예후 연관 — 순위 재정렬 없음
    #   명세 claude/SPEC-2ndTier-TierList_261026.md (잠금 2026-10-26 20:19 KST) · 근거 claude/RESULT-BPWV-v2-eval_261026.md
    #   왜  : 2차 재정렬(261019o 하이브리드 0.5/0.5 · v2 수축)은 사전 지정 환자 수준 nested CV 에서 생존 단독보다 낫지 않았다
    #         (N-P ΔC −0.012 [−0.027, +0.003] · v1 FMS −0.008). N-R · P-R 은 유전자 수준 예후 신호가 재현되지 않았다 (반분 r ≈ 0).
    #   무엇 (기준 · 순서는 사전 지정 — 결과를 보고 바꾸지 않는다):
    #     S 통계적 = Gatekeeper 입력 후보 안 Cox BH < 0.05 ([P-05] 그대로 · 전체 TRAIN)                     · 티어 안: Cox p
    #     R 재현   = 환자 수준 상보쌍 반표본 100쌍(반표본 200개). 후보 집합은 전체 TRAIN Gatekeeper 결과로 고정하고
    #                반표본마다 Cox 만 다시 적합 → Cox p 상위 k 선정 빈도 ≥ 0.6 · 선정된 반표본의 HR 방향(전체 TRAIN 과) 일치 ≥ 0.9
    #                k = min(20, ⌊후보 수 / 2⌋) — 우연 선정률 k/n 이 0.5 를 넘지 않게 (후보 40개 이상이면 k = 20 · GBM 세 트랙 해당)
    #                복원 부트스트랩을 쓰지 않는 이유: 같은 환자 중복으로 Cox 유의성이 부풀려진다 (v2 평가: BH 0개인 N-P 가
    #                부트스트랩 200회 중 171회 STRICT). 상보쌍 반표본 = CPSS (Shah & Samworth 2013)          · 티어 안: 빈도 → p
    #     C 후보   = 나머지 Gatekeeper 통과 유전자 · "예후 근거 미확립"                                      · 티어 안: 1차 RF 순
    #     궤적 주석 = d1 (N→P) · d2 (P→R) · 궤적 유형 (경계 ±0.3 log2 — Script 10 비단조 패턴과 같은 경계) · 19 수식 원값. 가중 · 결합 없음
    #     연관 분석 = 같은 반분 100회: A 절반의 θ̂ 를 궤적 특성 17개(F16 · F20 제외)로 ridge(GCV) 학습 → B 절반 θ̂ 와 Spearman (ρ_split).
    #                귀무 = 특성 행 순열 1000회 (유전자 교환 가능 가정 — 유전자 간 상관이 있으면 P 가 낙관적) · 순위에 쓰지 않는다
    #     트랙 판정 = 반분 θ̂ Spearman r 중앙값 < 0.05 → "유전자 수준 예후 신호 재현 안 됨 — S · R 은 결과대로 보고, 생존 마커 주장 안 함"
    #     θ̂ = sign(logFC) × β_Cox × SD(발현) — 위험 정렬 표준화 효과 (v2 평가 스크립트와 같은 정의 · 같은 반분 시드)
    #   하류 호환 : 00_FINAL_META_MASTER_RANKING.xlsx — Gene · logFC · HR · P_Value · Master_Rank 유지 (Master_Rank = S → R → C),
    #               Final_Master_Score = 1 − (Master_Rank − 1)/n (순위와 단조 — 하류는 정렬에만 쓴다) · Tier 등 열 추가
    # ════════════════════════════════════════════════════════════════════════════════════════════════
    T2 <- list(TRACK = "N-R", TOP_N = 20L, N_PAIR = 100L, FREQ_MIN = 0.6, DIR_MIN = 0.9, BH = 0.05,
               SEED = 20261026L, SIGNAL_R = 0.05, N_PERM = 1000L, TRAJ_DELTA = 0.3, REF_MIN_POOL = 300L,
               NA_MAX = 0.10, SD_MIN = 1e-6, EXCL_FEAT = c("F16_PROG", "F20_ANGLE"), MIN_ASSOC_GENES = 30L,
               N_FOLD = 5L, N_REPEAT = 10L, N_BOOT = 1000L, N_RAND = 100L,
               ALLOW_2CLASS = FALSE, CLASS_MIN = 2L, FAMILY = "GBM",
               SPEC = "claude/SPEC-2ndTier-TierList_261026.md (잠금 2026-10-26 20:19 KST)")
    ## 구 2차(BPWV 가중) 산출물이 같은 R 세션에 남아 있으면 하류(잠금 검증 · Deliverables)가 옛 값을 집는다 → 먼저 지운다
    suppressWarnings(rm(list = intersect(c("final_weights", "weight_mat", "X_meta", "score_matrix", "valid_scores", "bpwv_train_scores",
                                           "formula_registry", "perf_report", "Y_meta", "target_y_df", "HYBRID_W_SURV", "bpwv_qc_log",
                                           "bpwv_diag", "rho_leak", "final_master_ranking", "second_tier"), ls())))
    .t2_t_start <- Sys.time()

    # [P-09] 입력 행렬 검증 (구 블록 그대로) — F24(CV) 등 수식은 그룹 평균을 분모로 쓰므로 Z-score 행렬이면 발산한다
    .col_mean <- mean(colMeans(expr, na.rm = TRUE), na.rm = TRUE)
    if (abs(.col_mean) < 0.1) {
      stop(sprintf(
        "[FATAL] expr 행렬의 평균이 %.4f 입니다. Z-score 정규화된 행렬로 보입니다.\n  2차(궤적 주석) 입력은 원발 기준 정렬된 log2(TPM+1)이어야 합니다 (F24 분모 발산).",
        .col_mean))
    }
    message(sprintf("   -> [INPUT] expr matrix mean = %.3f (정렬 log2(TPM+1) 가정 통과)", .col_mean))

    ## ── [1] 3-way 컨텍스트 (궤적 주석 · 연관 분석 특성) ──────────────────────────────────────────
    message("-> [1] Loading 3-Way Context (trajectory annotation · association features)...")
    has_3way <- FALSE
    .t2_m3 <- tryCatch({
      m3 <- as.data.frame(readRDS(file.path(data_dir, "Combined_Meta_3WAY.rds")))
      e3 <- readRDS(file.path(data_dir, "Combined_Expr_3WAY_FULL.rds"))
      if (!"Sample" %in% colnames(m3)) m3 <- m3 %>% rownames_to_column("Sample")
      m3$Sample <- gsub("\\.", "-", m3$Sample)
      colnames(e3) <- gsub("\\.", "-", colnames(e3))
      cm <- intersect(m3$Sample, colnames(e3))
      m3 <- m3 %>% filter(Sample %in% cm) %>% arrange(match(Sample, cm))
      list(meta = m3, expr = as.matrix(e3[, m3$Sample, drop = FALSE]))
    }, error = function(e) { message("   ⚠️ [2ND-TIER] 3-way 파일 읽기 실패: ", conditionMessage(e)); NULL })
    if (is.null(.t2_m3))
      stop("[FATAL] 3-way 컨텍스트(Combined_Meta_3WAY.rds · Combined_Expr_3WAY_FULL.rds)를 읽지 못했습니다 — Part 1 을 먼저 실행하십시오.")
    meta_3way <- .t2_m3$meta; expr_3way <- .t2_m3$expr; rm(.t2_m3)
    .t2_minrec <- 1L
    if (exists("PAN_CANCER") && is.list(PAN_CANCER) && is.numeric(PAN_CANCER$BPWV_MIN_RECURRENCE))
      .t2_minrec <- max(1L, as.integer(PAN_CANCER$BPWV_MIN_RECURRENCE))
    .t2_nrec <- sum(meta_3way$Group == "Recurrence", na.rm = TRUE)
    has_3way <- .t2_nrec >= .t2_minrec
    .t2_need <- c("Normal", "Primary", if (has_3way) "Recurrence")
    .t2_gn <- vapply(.t2_need, function(g) sum(meta_3way$Group == g, na.rm = TRUE), integer(1))
    message(sprintf("   [2ND-TIER] 3-way n: %s · 재발 하한 %d → %s 컨텍스트",
                    paste(names(.t2_gn), .t2_gn, sep = "=", collapse = " / "), .t2_minrec, if (has_3way) "3-way" else "2-class"))
    if (!has_3way && !T2$ALLOW_2CLASS)
      stop(sprintf("[FATAL] %s 트랙은 3-way(N · P · R) 컨텍스트가 필수입니다 — 재발 표본 %d개 (하한 %d).", T2$TRACK, .t2_nrec, .t2_minrec))
    if (any(.t2_gn < T2$CLASS_MIN))
      stop(sprintf("[FATAL] 3-way 클래스 표본 부족: %s (각 %d 이상 필요)",
                   paste(names(.t2_gn)[.t2_gn < T2$CLASS_MIN], .t2_gn[.t2_gn < T2$CLASS_MIN], sep = "=", collapse = ", "), T2$CLASS_MIN))
    if (!has_3way) message("   ⚠ [FIX-2CLASS] 3-way 컨텍스트 없음 — eR 을 eP 로 대체하고 d2 = 0 으로 둡니다 (궤적 주석은 N→P 만 의미가 있다).")

    ## ── [2] 공통 함수 (14-BPWV-R_v2_eval_261026.R 에서 실데이터로 검증된 함수 이식) ─────────────────
    .t2_lfc_map <- stats::setNames(as.numeric(deg_res$logFC), as.character(deg_res$Gene))
    .t2_lfc_map <- .t2_lfc_map[!duplicated(names(.t2_lfc_map))]
    .t2_lfc <- function(g) { v <- unname(.t2_lfc_map[g]); v[is.na(v)] <- 0; v }           # Gatekeeper 와 같은 규칙 (DEG 표에 없으면 0)
    .t2_sgn <- function(x) { s <- sign(x); s[!is.finite(s) | s == 0] <- 1; s }
    T2_COX_ENGINE <- "coxph.fit"
    .t2_cox1 <- function(x, tm, st) {                     # 단변량 Cox — β · SE · Wald p (summary.coxph 와 같은 p)
      ok <- is.finite(x) & is.finite(tm) & !is.na(st)
      if (!all(ok)) { x <- x[ok]; tm <- tm[ok]; st <- st[ok] }
      if (length(x) < 3L || !isTRUE(stats::sd(x) > 0)) return(c(NA_real_, NA_real_, NA_real_))
      if (identical(T2_COX_ENGINE, "coxph")) {
        f <- tryCatch(survival::coxph(survival::Surv(tm, st) ~ x), error = function(e) NULL)
        if (is.null(f)) return(c(NA_real_, NA_real_, NA_real_))
        cf <- summary(f)$coefficients
        return(c(cf[1, 1], cf[1, 3], cf[1, 5]))
      }
      f <- tryCatch(suppressWarnings(survival::coxph.fit(
        x = matrix(x, ncol = 1L), y = survival::Surv(tm, st), strata = NULL, offset = rep(0, length(x)),
        init = NULL, control = survival::coxph.control(), weights = NULL, method = "efron",
        rownames = NULL, resid = FALSE, nocenter = c(-1, 0, 1))), error = function(e) NULL)
      if (is.null(f) || is.null(f$var) || !is.finite(f$coefficients[1])) return(c(NA_real_, NA_real_, NA_real_))
      b <- unname(f$coefficients[1]); se <- sqrt(f$var[1L, 1L])
      c(b, se, stats::pchisq((b / se)^2, 1, lower.tail = FALSE))
    }
    .t2_cox_many <- function(E, tm, st) {
      out <- t(vapply(seq_len(nrow(E)), function(i) .t2_cox1(as.numeric(E[i, ]), tm, st), numeric(3)))
      dimnames(out) <- list(rownames(E), c("beta", "se", "p")); out
    }
    .t2_rank01 <- function(x) {                           # 구 rank_normalize 와 같음 ([0,1], NA 유지)
      if (length(stats::na.omit(x)) <= 1 || stats::sd(x, na.rm = TRUE) < 1e-9) return(rep(0.5, length(x)))
      r <- rank(x, na.last = "keep", ties.method = "average"); (r - 1) / (sum(!is.na(x)) - 1)
    }
    .t2_cidx <- function(tm, st, s) {                      # 점수가 클수록 위험 (구 .bpwv_c 와 같음)
      ok <- is.finite(s) & is.finite(tm) & !is.na(st)
      if (sum(st[ok]) < 1) return(NA_real_)
      tryCatch(unname(survival::concordance(survival::Surv(tm[ok], st[ok]) ~ s[ok], reverse = TRUE)$concordance),
               error = function(e) NA_real_)
    }
    .t2_gatekeeper <- function(cx, raw_genes) {            # Script 5 Gatekeeper ([P-05] BH · Paradox · 3단 모드) 와 같은 규칙
      g <- raw_genes[raw_genes %in% rownames(cx)]
      b <- cx[g, "beta"]; p <- cx[g, "p"]; ok <- is.finite(b) & is.finite(p)
      g <- g[ok]; hr <- exp(b[ok]); p <- p[ok]; lf <- .t2_lfc(g)
      df <- data.frame(Gene = g, logFC = lf, HR = hr, P_Value = p,
                       Is_Paradox = (lf > 0 & hr < 1) | (lf < 0 & hr > 1), stringsAsFactors = FALSE)
      df$Cox_adjP <- stats::p.adjust(df$P_Value, method = "BH"); df$BH_m <- nrow(df); df$Is_Sig <- df$Cox_adjP < 0.05
      mode <- "STRICT"; keep <- df$Is_Sig & !df$Is_Paradox
      if (sum(keep) < 2) { mode <- "RELAXED_PVALUE"; keep <- !df$Is_Paradox }
      if (sum(keep) < 2) { mode <- "DISABLED"; keep <- rep(TRUE, nrow(df)) }
      list(mode = mode, final = df$Gene[keep], df = df)
    }
    .t2_split <- function(h, ptev, seed) {                 # 환자 상보쌍: 사건 상태로 층화한 무작위 반분 (v2 평가 .half_task 와 같은 시드 규칙)
      set.seed(seed + 500000L + h)
      a <- logical(length(ptev))
      for (e in sort(unique(ptev))) { i <- which(ptev == e); i <- i[sample.int(length(i))]; a[i] <- rep_len(c(TRUE, FALSE), length(i)) }
      a
    }
    .t2_selagr <- function(P, Bm, b_full, k) {             # 반표본별 Cox p 상위 k 선정 · HR 방향(전체 TRAIN 과) 일치
      SEL <- matrix(FALSE, nrow(P), ncol(P))
      for (j in seq_len(ncol(P))) {
        pj <- P[, j]; ok <- which(is.finite(pj))
        if (!length(ok)) next
        o <- ok[order(pj[ok], -abs(Bm[ok, j]))]
        SEL[head(o, k), j] <- TRUE
      }
      AGR <- sign(Bm) == sign(b_full); AGR[is.na(AGR)] <- FALSE
      list(SEL = SEL, AGR = AGR)
    }
    .t2_tier <- function(cand, gkdf, SEL, AGR) {           # 사전 지정 티어 규칙 (S → R → C) · 티어 안 정렬
      d <- gkdf[match(cand, gkdf$Gene), , drop = FALSE]
      nh <- ncol(SEL); nsel <- rowSums(SEL)
      freq <- nsel / nh
      dirc <- ifelse(nsel > 0, rowSums(SEL & AGR) / pmax(nsel, 1), NA_real_)
      tier <- ifelse(is.finite(d$Cox_adjP) & d$Cox_adjP < T2$BH, "S",
                     ifelse(is.finite(freq) & freq >= T2$FREQ_MIN & is.finite(dirc) & dirc >= T2$DIR_MIN, "R", "C"))
      rf <- seq_along(cand)
      o <- order(match(tier, c("S", "R", "C")),
                 ifelse(tier == "S", d$P_Value, NA_real_),
                 ifelse(tier == "R", -freq, NA_real_), ifelse(tier == "R", d$P_Value, NA_real_),
                 ifelse(tier == "C", rf, NA_real_), -abs(d$logFC), rf)
      out <- data.frame(Gene = cand[o], Tier = tier[o], logFC = d$logFC[o], HR = d$HR[o], P_Value = d$P_Value[o],
                        Cox_adjP = d$Cox_adjP[o], Is_Paradox = d$Is_Paradox[o],
                        Selection_Freq = round(freq[o], 4), Direction_Consistency = round(dirc[o], 4),
                        N_Halves_Selected = as.integer(nsel[o]), RF_Rank = rf[o], stringsAsFactors = FALSE)
      out$Master_Rank <- seq_len(nrow(out))
      out$Tier_Rank <- stats::ave(out$Master_Rank, out$Tier, FUN = seq_along)
      out
    }
    .t2_traj_class <- function(d1, d2, dl = T2$TRAJ_DELTA, three = TRUE) {   # 경계 ±0.3 log2 = Script 10 비단조 패턴과 같은 경계
      s1 <- ifelse(d1 > dl, "U", ifelse(d1 < -dl, "D", "F"))
      if (!three) {
        out <- unname(c(U = "Up (N<P)", F = "Flat (N≈P)", D = "Down (N>P)")[s1]); out[!is.finite(d1)] <- NA_character_; return(out)
      }
      s2 <- ifelse(d2 > dl, "U", ifelse(d2 < -dl, "D", "F"))
      lab <- c(UU = "Stair_Up (N<P<R)", UF = "Up_then_Plateau (N<P≈R)", UD = "Peaking (N<P>R)",
               FU = "Stagnant_Up (N≈P<R)", FF = "Flat (N≈P≈R)", FD = "Stagnant_Down (N≈P>R)",
               DU = "Bottoming (N>P<R)", DF = "Down_then_Plateau (N>P≈R)", DD = "Stair_Down (N>P>R)")
      out <- unname(lab[paste0(s1, s2)]); out[!is.finite(d1) | !is.finite(d2)] <- NA_character_; out
    }
    ## 연관 분석용 ridge — GCV 로 λ 선택 (닫힌 해 · 결정적). 관측과 귀무(특성 행 순열)에 같은 절차를 쓴다
    .t2_ridge_prep <- function(X) {
      X <- as.matrix(X); mu <- colMeans(X); sdv <- apply(X, 2, stats::sd)
      keep <- is.finite(sdv) & sdv > 1e-12
      Xs <- sweep(sweep(X[, keep, drop = FALSE], 2, mu[keep], "-"), 2, sdv[keep], "/")
      sv <- svd(Xs); kd <- sv$d > 1e-8 * max(sv$d)
      list(U = sv$u[, kd, drop = FALSE], d2 = sv$d[kd]^2, p = sum(keep))
    }
    .t2_ridge_fit <- function(U, d2, Y) {                  # Y: 유전자 × 반분 (열마다 λ 를 GCV 로 따로 고른다)
      n <- nrow(Y); ym <- colMeans(Y); Yc <- sweep(Y, 2, ym, "-")
      Z <- crossprod(U, Yc)
      lam <- mean(d2) * 10^seq(-6, 3, length.out = 60)
      S <- outer(d2, lam, function(a, b) a / (a + b))
      RSS <- matrix(colSums(Yc^2), nrow = length(lam), ncol = ncol(Y), byrow = TRUE) - crossprod(2 * S - S^2, Z^2)
      df <- 1 + colSums(S)
      GCV <- (RSS / n) / (1 - df / n)^2
      best <- apply(GCV, 2, which.min)
      sweep(U %*% (S[, best, drop = FALSE] * Z), 2, ym, "+")
    }
    .t2_rankscale <- function(Y) scale(apply(Y, 2, rank))
    .t2_colspear <- function(M, RB) { RM <- .t2_rankscale(M); colSums(RM * RB) / (nrow(M) - 1) }

    ## ── [3] 생존 코호트 (Gatekeeper 와 같은 pri_surv_ml) · 환자 단위 ─────────────────────────────
    .t2_sv <- as.data.frame(pri_surv_ml)
    .t2_sv <- .t2_sv[.t2_sv$Sample %in% colnames(expr), , drop = FALSE]
    .t2_pc <- intersect(c("PatientID", "Patient_ID_short", "Patient_ID"), colnames(.t2_sv))[1]
    .t2_pid <- if (!is.na(.t2_pc)) as.character(.t2_sv[[.t2_pc]]) else as.character(.t2_sv$Sample)
    .t2_bad <- is.na(.t2_pid) | !nzchar(.t2_pid); .t2_pid[.t2_bad] <- as.character(.t2_sv$Sample)[.t2_bad]
    T2_TM <- as.numeric(.t2_sv$OS_Time); T2_ST <- as.numeric(.t2_sv$OS_Status)
    T2_PT <- unique(.t2_pid); T2_PT1 <- match(T2_PT, .t2_pid); T2_PTEV <- T2_ST[T2_PT1]
    T2_IDX <- split(seq_len(nrow(.t2_sv)), factor(.t2_pid, levels = T2_PT))
    T2_COHORT <- data.frame(Group = paste(unique(as.character(.t2_sv$Group)), collapse = "+"), Samples = nrow(.t2_sv),
                            Patients = length(T2_PT), Events_Samples = sum(T2_ST == 1), Events_Patients_First = sum(T2_PTEV == 1),
                            stringsAsFactors = FALSE)
    message(sprintf("   [2ND-TIER] 생존 코호트 %s: 표본 %d · 환자 %d · 사건(표본) %d · 사건(환자 첫 표본) %d",
                    T2_COHORT$Group, T2_COHORT$Samples, T2_COHORT$Patients, T2_COHORT$Events_Samples, T2_COHORT$Events_Patients_First))

    ## ── [4] 참조 풀 (구 [BPWV-REF] · [REF-EXPAND] 와 같은 규칙) · Cox 대상 유전자 ─────────────────
    .t2_ok3 <- rownames(expr)[rownames(expr) %in% rownames(expr_3way)]
    T2_REF <- unique(c(deg_pool_genes, final_genes)); T2_REF <- T2_REF[T2_REF %in% .t2_ok3]
    .t2_ref_n0 <- length(T2_REF)
    if (length(T2_REF) < T2$REF_MIN_POOL && "P.Value" %in% colnames(deg_res)) {
      .t2_add <- as.character(deg_res$Gene[order(deg_res$P.Value)])
      .t2_add <- setdiff(.t2_add[.t2_add %in% .t2_ok3], T2_REF)
      T2_REF <- unique(c(T2_REF, head(.t2_add, T2$REF_MIN_POOL - length(T2_REF))))
      message(sprintf("   [REF-EXPAND] 참조 풀 %d개 < %d — DEG 결과 P 값 순으로 %d개 보충", .t2_ref_n0, T2$REF_MIN_POOL, length(T2_REF) - .t2_ref_n0))
    }
    T2_RAWG <- unique(as.character(raw_final_genes[!is.na(raw_final_genes) & raw_final_genes %in% rownames(expr)]))   # Gatekeeper 입력 (1차 RF 순)
    T2_G <- unique(c(T2_REF, final_genes, T2_RAWG))
    T2_EX <- as.matrix(expr[T2_G, .t2_sv$Sample, drop = FALSE])
    T2_SGN <- stats::setNames(.t2_sgn(.t2_lfc(T2_G)), T2_G)
    .t2_chk <- vapply(head(final_genes, 30), function(g) {
      x <- as.numeric(T2_EX[g, ])
      f <- tryCatch(summary(survival::coxph(survival::Surv(T2_TM, T2_ST) ~ x))$coefficients, error = function(e) NULL)
      a <- .t2_cox1(x, T2_TM, T2_ST)
      if (is.null(f)) NA_real_ else max(abs(f[1, 1] - a[1]) / max(1, abs(f[1, 1])), abs(log10(pmax(f[1, 5], 1e-300)) - log10(pmax(a[3], 1e-300))))
    }, numeric(1))
    if (!(length(.t2_chk) && all(is.finite(.t2_chk)) && max(.t2_chk) < 1e-6)) {
      T2_COX_ENGINE <- "coxph"
      message("   ⚠️ [2ND-TIER] coxph.fit 결과가 coxph() 와 어긋남 → coxph() 로 전환 (느림)")
    }
    T2_CX <- .t2_cox_many(T2_EX, T2_TM, T2_ST)
    T2_SD <- apply(T2_EX, 1, stats::sd)
    .t2_gk <- as.data.frame(surv_check_df)[match(final_genes, surv_check_df$Gene), , drop = FALSE]
    .t2_dp <- suppressWarnings(max(abs(log10(pmax(.t2_gk$P_Value, 1e-300)) - log10(pmax(T2_CX[final_genes, "p"], 1e-300))), na.rm = TRUE))
    message(sprintf("-> [2] 참조 풀 %d개 (DEG 풀 ∪ 후보 %d개) · Cox 대상 %d개 · 엔진 %s · Gatekeeper p 재현 최대 |Δlog10 p| = %.1e",
                    length(T2_REF), length(final_genes), length(T2_G), T2_COX_ENGINE, .t2_dp))

    ## ── [5] 궤적 주석: 19 수식 원값 · d1 · d2 (구 BPWV-R 수식 그대로 · 가중 없음) ────────────────────
    message(sprintf("-> [3] Trajectory annotation: 19 formula raw values on %d genes (reference pool + candidates)...", length(T2_REF)))
    .t2_safe <- function(v, fallback = 0) {
      if (length(v) != 1L) return(NA_real_)
      if (is.na(v) && !is.nan(v)) return(NA_real_)
      if (is.finite(v)) return(v)
      fallback
    }
    .t2_cv_safe <- function(v, floor = 1.0) { m <- mean(v, na.rm = TRUE); if (!is.finite(m) || m < floor) return(NA_real_); stats::sd(v, na.rm = TRUE) / m }
    if (!requireNamespace("transport", quietly = TRUE)) install.packages("transport")
    if (!requireNamespace("moments",   quietly = TRUE)) install.packages("moments")
    T2_FORMULAS <- list(
      F02_L1     = function(eN,eP,eR,d1,d2,lfc,hr) abs(d1) + abs(d2),
      F11_LINF   = function(eN,eP,eR,d1,d2,lfc,hr) max(abs(d1), abs(d2)),
      F04_WASS   = function(eN,eP,eR,d1,d2,lfc,hr) transport::wasserstein1d(eP,eN) + transport::wasserstein1d(eR,eP),
      F05_KS     = function(eN,eP,eR,d1,d2,lfc,hr) suppressWarnings(stats::ks.test(eP,eN)$statistic + stats::ks.test(eR,eP)$statistic),
      F07_COHEN  = function(eN,eP,eR,d1,d2,lfc,hr) {
        cd <- function(a,b) abs(mean(a)-mean(b)) /
          sqrt(((length(a)-1)*stats::var(a) + (length(b)-1)*stats::var(b)) / (length(a)+length(b)-2))
        cd(eP,eN) + cd(eR,eP) },
      F03_ANOVA  = function(eN,eP,eR,d1,d2,lfc,hr) stats::var(c(mean(eN),mean(eP),mean(eR))) / mean(c(stats::var(eN),stats::var(eP),stats::var(eR))),
      F09_VARD   = function(eN,eP,eR,d1,d2,lfc,hr) abs(stats::var(eP)-stats::var(eN)) + abs(stats::var(eR)-stats::var(eP)),
      F25_SKEW   = function(eN,eP,eR,d1,d2,lfc,hr) abs(moments::skewness(eP)-moments::skewness(eN)) + abs(moments::skewness(eR)-moments::skewness(eP)),
      F26_KURT   = function(eN,eP,eR,d1,d2,lfc,hr) abs(moments::kurtosis(eP)-moments::kurtosis(eN)) + abs(moments::kurtosis(eR)-moments::kurtosis(eP)),
      F27_Q75    = function(eN,eP,eR,d1,d2,lfc,hr) abs(stats::quantile(eP,.75)-stats::quantile(eN,.75)) + abs(stats::quantile(eR,.75)-stats::quantile(eP,.75)),
      F24_CV     = function(eN,eP,eR,d1,d2,lfc,hr) {
        a <- .t2_cv_safe(eN); b <- .t2_cv_safe(eP); c <- .t2_cv_safe(eR)
        if (any(is.na(c(a,b,c)))) return(NA_real_)
        abs(b-a) + abs(c-b) },
      F12_SUM    = function(eN,eP,eR,d1,d2,lfc,hr) d1 + d2,
      F13_DIFF   = function(eN,eP,eR,d1,d2,lfc,hr) d2 - d1,
      F20_ANGLE  = function(eN,eP,eR,d1,d2,lfc,hr) atan2(d2, d1),
      F30_TURN   = function(eN,eP,eR,d1,d2,lfc,hr) if (sign(d1) != sign(d2)) sqrt(abs(d1)*abs(d2)) else 0,
      F16_PROG   = function(eN,eP,eR,d1,d2,lfc,hr) (abs(d1)+abs(d2)) * abs(log2(pmax(hr, 1e-6))),
      F22_NRRANK = function(eN,eP,eR,d1,d2,lfc,hr) {
        rk <- rank(c(eN,eR))
        abs(stats::median(rk[seq_along(eN)]) - stats::median(rk[length(eN)+seq_along(eR)])) },
      F29_EDDR   = function(eN,eP,eR,d1,d2,lfc,hr) abs(mean(eP)-mean(eN)) * abs(mean(eR) - 2*mean(eP) + mean(eN)),
      F31_VAREXP = function(eN,eP,eR,d1,d2,lfc,hr) stats::var(eP) / (0.5*(stats::var(eN)+stats::var(eR)) + 1e-6))
    .t2_G3 <- unique(c(T2_REF, final_genes[final_genes %in% rownames(expr_3way)]))
    .t2_msk <- list(N = meta_3way$Group %in% "Normal", P = meta_3way$Group %in% "Primary",
                    R = meta_3way$Group %in% if (has_3way) "Recurrence" else "Primary")   # [FIX-2CLASS] 재발 축이 없으면 eR = eP · d2 = 0
    .t2_EN <- expr_3way[.t2_G3, .t2_msk$N, drop = FALSE]; .t2_EP <- expr_3way[.t2_G3, .t2_msk$P, drop = FALSE]
    .t2_ER <- expr_3way[.t2_G3, .t2_msk$R, drop = FALSE]
    T2_D1 <- rowMeans(.t2_EP, na.rm = TRUE) - rowMeans(.t2_EN, na.rm = TRUE)
    T2_D2 <- rowMeans(.t2_ER, na.rm = TRUE) - rowMeans(.t2_EP, na.rm = TRUE)
    .t2_lfcv <- .t2_lfc(.t2_G3); .t2_hrv <- exp(T2_CX[.t2_G3, "beta"]); .t2_hrv[!is.finite(.t2_hrv)] <- 1
    .t2_t0 <- Sys.time()
    T2_RAW <- matrix(NA_real_, nrow = length(.t2_G3), ncol = length(T2_FORMULAS), dimnames = list(.t2_G3, names(T2_FORMULAS)))
    for (fn in names(T2_FORMULAS)) {                    # 구 .mk 와 같다: 수식 하나에서 오류가 나면 그 수식 전체가 NA
      .f <- T2_FORMULAS[[fn]]
      T2_RAW[, fn] <- tryCatch(as.numeric(vapply(seq_along(.t2_G3), function(i) {
        eN <- as.numeric(.t2_EN[i, ]); eP <- as.numeric(.t2_EP[i, ]); eR <- as.numeric(.t2_ER[i, ])
        as.numeric(.t2_safe(.f(eN, eP, eR, T2_D1[i], T2_D2[i], .t2_lfcv[i], .t2_hrv[i])))
      }, numeric(1))), error = function(e) rep(NA_real_, length(.t2_G3)))
    }
    rm(.t2_EN, .t2_EP, .t2_ER)
    message(sprintf("   -> 수식 %d개 × 유전자 %d개 (%.0f초) · 계산 불가(NA) 비율 최대 %.1f%%", ncol(T2_RAW), nrow(T2_RAW),
                    as.numeric(difftime(Sys.time(), .t2_t0, units = "secs")), 100 * max(colMeans(!is.finite(T2_RAW)))))

    ## ── [6] 환자 수준 상보쌍 반표본 100쌍 — Cox 만 다시 적합 (후보 고정 · 참조 풀 θ̂ 함께) ─────────────
    .t2_half_task <- function(h) {
      a <- .t2_split(h, T2_PTEV, T2$SEED)
      fit <- function(sel) {
        ii <- unlist(T2_IDX[sel], use.names = FALSE); E <- T2_EX[, ii, drop = FALSE]
        cx <- .t2_cox_many(E, T2_TM[ii], T2_ST[ii]); sdg <- apply(E, 1, stats::sd)
        list(b = cx[, "beta"], p = cx[, "p"], th = T2_SGN * cx[, "beta"] * sdg)
      }
      list(A = fit(a), B = fit(!a))
    }
    .t2_mkcl <- function(n, export, env) {
      cl <- parallel::makePSOCKcluster(n)
      parallel::clusterEvalQ(cl, { suppressPackageStartupMessages(library(survival)); NULL })
      parallel::clusterExport(cl, export, envir = env)
      cl
    }
    .t2_ncore <- max(1L, min(T2$N_PAIR, parallel::detectCores(logical = TRUE) - 1L), na.rm = TRUE)
    message(sprintf("-> [4] Complementary patient half-samples: %d pairs (%d halves) · Cox on %d genes · cores %d ...",
                    T2$N_PAIR, 2L * T2$N_PAIR, length(T2_G), .t2_ncore))
    .t2_t0 <- Sys.time()
    .t2_cl <- NULL
    if (.t2_ncore > 1)
      .t2_cl <- tryCatch(.t2_mkcl(.t2_ncore, c("T2", "T2_EX", "T2_TM", "T2_ST", "T2_IDX", "T2_PTEV", "T2_SGN", "T2_COX_ENGINE",
                                               ".t2_cox1", ".t2_cox_many", ".t2_split", ".t2_half_task"), environment()),
                         error = function(e) { message("   ⚠️ [2ND-TIER] 병렬 클러스터 생성 실패 → 직렬 실행: ", conditionMessage(e)); NULL })
    T2_HALVES <- tryCatch(if (is.null(.t2_cl)) lapply(seq_len(T2$N_PAIR), .t2_half_task) else
                            parallel::parLapplyLB(.t2_cl, seq_len(T2$N_PAIR), .t2_half_task),
                          error = function(e) { if (!is.null(.t2_cl)) try(parallel::stopCluster(.t2_cl), silent = TRUE)
                            stop("[2ND-TIER] 반표본 Cox 재적합 실패: ", conditionMessage(e)) })
    message(sprintf("   -> 반표본 Cox 완료 (%.1f분)", as.numeric(difftime(Sys.time(), .t2_t0, units = "mins"))))
    .t2_mat <- function(part, field, genes)
      matrix(vapply(T2_HALVES, function(x) unname(x[[part]][[field]][genes]), numeric(length(genes))), nrow = length(genes),
             dimnames = list(genes, NULL))
    T2_P <- cbind(.t2_mat("A", "p", final_genes), .t2_mat("B", "p", final_genes))      # 후보 × 반표본 200
    T2_B <- cbind(.t2_mat("A", "b", final_genes), .t2_mat("B", "b", final_genes))

    ## ── [7] 티어 판정 (S → R → C) ─────────────────────────────────────────────────────────────
    T2_K <- as.integer(max(1L, min(T2$TOP_N, floor(length(final_genes) / 2))))
    .t2_SA <- .t2_selagr(T2_P, T2_B, log(.t2_gk$HR), T2_K)
    T2_TAB <- .t2_tier(final_genes, .t2_gk, .t2_SA$SEL, .t2_SA$AGR)
    T2_TAB$d1_N_to_P <- round(unname(T2_D1[T2_TAB$Gene]), 4)
    T2_TAB$d2_P_to_R <- if (has_3way) round(unname(T2_D2[T2_TAB$Gene]), 4) else NA_real_
    T2_TAB$Trajectory_Class <- .t2_traj_class(T2_TAB$d1_N_to_P, T2_TAB$d2_P_to_R, three = has_3way)
    T2_TAB$Risk_Aligned_Effect <- round(unname(T2_SGN[T2_TAB$Gene] * T2_CX[T2_TAB$Gene, "beta"] * T2_SD[T2_TAB$Gene]), 5)
    T2_TAB$Final_Master_Score <- round(1 - (T2_TAB$Master_Rank - 1) / nrow(T2_TAB), 6)
    T2_TAB$Tier_Label <- c(S = "S: Cox BH < 0.05 (전체 TRAIN)", R = "R: 반표본 재현 (빈도 ≥ 0.6 · 방향 ≥ 0.9)",
                           C = "C: 예후 근거 미확립 (1차 RF 순)")[T2_TAB$Tier]
    final_master_ranking <- T2_TAB[, c("Gene", "Master_Rank", "Tier", "Tier_Rank", "Final_Master_Score", "logFC", "HR", "P_Value",
                                       "Cox_adjP", "Is_Paradox", "Selection_Freq", "Direction_Consistency", "N_Halves_Selected",
                                       "RF_Rank", "d1_N_to_P", "d2_P_to_R", "Trajectory_Class", "Risk_Aligned_Effect", "Tier_Label")]
    .t2_nt <- table(factor(final_master_ranking$Tier, levels = c("S", "R", "C")))
    message(sprintf("   [2ND-TIER] Gatekeeper %s · 후보 %d개 · k = %d (우연 선정률 %.2f) → S %d · R %d · C %d",
                    gatekeeper_mode, nrow(final_master_ranking), T2_K, T2_K / nrow(final_master_ranking), .t2_nt["S"], .t2_nt["R"], .t2_nt["C"]))
    if (any(final_master_ranking$Tier == "S" & final_master_ranking$Is_Paradox %in% TRUE))
      message("   ⚠️ [2ND-TIER] S 티어에 Paradox 유전자가 있음 (Gatekeeper DISABLED) — 방향 해석 주의 (Is_Paradox 열)")

    ## ── [8] 트랙 단위 예후 신호 판정 (반분 θ̂ 재현도) ─────────────────────────────────────────────
    .t2_r <- function(a, b) suppressWarnings(stats::cor(a, b, method = "spearman", use = "complete.obs"))
    .t2_thA <- .t2_mat("A", "th", T2_REF); .t2_thB <- .t2_mat("B", "th", T2_REF)
    .t2_yA <- -log10(.t2_mat("A", "p", T2_REF) + 1e-9); .t2_yB <- -log10(.t2_mat("B", "p", T2_REF) + 1e-9)
    T2_HALF <- data.frame(Pair = seq_len(T2$N_PAIR),
                          r_signed = vapply(seq_len(T2$N_PAIR), function(h) .t2_r(.t2_thA[, h], .t2_thB[, h]), numeric(1)),
                          r_unsigned = vapply(seq_len(T2$N_PAIR), function(h) .t2_r(.t2_yA[, h], .t2_yB[, h]), numeric(1)),
                          rho_split = NA_real_, stringsAsFactors = FALSE)
    T2_HALF$Spearman_Brown <- 2 * T2_HALF$r_signed / (1 + T2_HALF$r_signed)
    .t2_rmed <- stats::median(T2_HALF$r_signed, na.rm = TRUE)
    T2_SIGNAL <- isTRUE(.t2_rmed >= T2$SIGNAL_R)

    ## ── [9] 궤적–예후 연관 (독립 결과 · 순위에 쓰지 않음) ──────────────────────────────────────────
    T2_ASSOC <- data.frame(Item = "궤적–예후 연관", Value = "생략", stringsAsFactors = FALSE)
    .t2_obs_med <- NA_real_; .t2_perm_p <- NA_real_; .t2_null <- numeric(0)
    .t2_feat <- setdiff(colnames(T2_RAW), T2$EXCL_FEAT)
    .t2_R <- T2_RAW[T2_REF, .t2_feat, drop = FALSE]
    .t2_kf <- vapply(.t2_feat, function(fn) { v <- .t2_R[, fn]; v[!is.finite(v)] <- NA_real_
      (sum(is.na(v)) / length(v) <= T2$NA_MAX) && isTRUE(stats::sd(v, na.rm = TRUE) > T2$SD_MIN) }, logical(1))
    T2_X2 <- matrix(vapply(.t2_feat[.t2_kf], function(fn) { v <- .t2_R[, fn]; v[!is.finite(v)] <- NA_real_
      z <- .t2_rank01(v); z[is.na(z)] <- 0.5; z }, numeric(length(T2_REF))), nrow = length(T2_REF),
      dimnames = list(T2_REF, .t2_feat[.t2_kf]))
    .t2_trn <- !(T2_REF %in% final_genes) & rowSums(!is.finite(.t2_thA)) == 0 & rowSums(!is.finite(.t2_thB)) == 0
    if (sum(.t2_trn) >= T2$MIN_ASSOC_GENES && ncol(T2_X2) >= 2) {
      .t2_rp <- .t2_ridge_prep(T2_X2[.t2_trn, , drop = FALSE])
      .t2_YA <- .t2_thA[.t2_trn, , drop = FALSE]
      .t2_RB <- .t2_rankscale(.t2_thB[.t2_trn, , drop = FALSE])
      T2_HALF$rho_split <- .t2_colspear(.t2_ridge_fit(.t2_rp$U, .t2_rp$d2, .t2_YA), .t2_RB)
      .t2_obs_med <- stats::median(T2_HALF$rho_split, na.rm = TRUE)
      .t2_perm_task <- function(p) {
        set.seed(T2$SEED + 600000L + p)
        pi <- sample.int(nrow(.t2_rp$U))
        stats::median(.t2_colspear(.t2_ridge_fit(.t2_rp$U[pi, , drop = FALSE], .t2_rp$d2, .t2_YA), .t2_RB), na.rm = TRUE)
      }
      message(sprintf("-> [5] Trajectory–prognosis association: ρ_split (ridge-GCV, %d features, %d genes) · null %d feature-row permutations ...",
                      ncol(T2_X2), sum(.t2_trn), T2$N_PERM))
      .t2_t0 <- Sys.time()
      .t2_null <- tryCatch({
        if (!is.null(.t2_cl)) {
          parallel::clusterExport(.t2_cl, c(".t2_rp", ".t2_YA", ".t2_RB", ".t2_ridge_fit", ".t2_rankscale", ".t2_colspear", ".t2_perm_task"),
                                  envir = environment())
          unlist(parallel::parLapplyLB(.t2_cl, seq_len(T2$N_PERM), .t2_perm_task))
        } else vapply(seq_len(T2$N_PERM), .t2_perm_task, numeric(1))
      }, error = function(e) { message("   ⚠️ [2ND-TIER] 연관 순열 실패: ", conditionMessage(e)); numeric(0) })
      .t2_perm_p <- if (length(.t2_null) && is.finite(.t2_obs_med))
        (sum(.t2_null >= .t2_obs_med, na.rm = TRUE) + 1) / (sum(is.finite(.t2_null)) + 1) else NA_real_
      T2_ASSOC <- data.frame(
        Item = c("ρ_split 중앙값 (A 절반 학습 → B 절반 θ̂)", "ρ_split 5% 분위", "ρ_split 95% 분위", "순열 귀무 평균", "순열 귀무 SD",
                 "순열 귀무 95% 분위", "순열 P (단측, ≥)", "순열 수 (유효)", "특성 수", "분석 유전자 수 (후보 제외 · 200 반표본 모두 계산 가능)",
                 "모형", "귀무", "주의"),
        Value = c(sprintf("%.4f", .t2_obs_med), sprintf("%.4f", stats::quantile(T2_HALF$rho_split, 0.05, na.rm = TRUE)),
                  sprintf("%.4f", stats::quantile(T2_HALF$rho_split, 0.95, na.rm = TRUE)),
                  sprintf("%.4f", mean(.t2_null, na.rm = TRUE)), sprintf("%.4f", stats::sd(.t2_null, na.rm = TRUE)),
                  sprintf("%.4f", stats::quantile(.t2_null, 0.95, na.rm = TRUE, names = FALSE)),
                  if (is.finite(.t2_perm_p)) sprintf("%.4f", .t2_perm_p) else "NA",
                  sprintf("%d", sum(is.finite(.t2_null))), sprintf("%d", ncol(T2_X2)), sprintf("%d", sum(.t2_trn)),
                  "ridge (특성 표준화 · λ = GCV 최소 · 닫힌 해) — v2 평가는 cv.glmnet(alpha = 0) 이었다",
                  "특성 행(유전자) 순열 · 같은 순열을 100 반분에 공통 적용 · 반분마다 λ 다시 선택",
                  "유전자 교환 가능 가정 (경쟁적 귀무) — 공발현 모듈로 유전자 간 상관이 있으면 P 가 낙관적이다 (Goeman & Bühlmann 2007). 서술적 근거로만 쓴다"),
        stringsAsFactors = FALSE)
      message(sprintf("   -> ρ_split 중앙값 %.3f · 귀무 평균 %.3f · P = %s (%.1f분)", .t2_obs_med, mean(.t2_null, na.rm = TRUE),
                      if (is.finite(.t2_perm_p)) sprintf("%.4f", .t2_perm_p) else "NA", as.numeric(difftime(Sys.time(), .t2_t0, units = "mins"))))
    } else {
      T2_ASSOC$Value <- sprintf("생략 — 분석 가능 유전자 %d개 (< %d) 또는 특성 %d개 (< 2)", sum(.t2_trn), T2$MIN_ASSOC_GENES, ncol(T2_X2))
      message("   ⚠️ [2ND-TIER] 궤적–예후 연관 생략: ", T2_ASSOC$Value)
    }
    if (!is.null(.t2_cl)) { try(parallel::stopCluster(.t2_cl), silent = TRUE); .t2_cl <- NULL }

    .t2_stmt <- if (!T2_SIGNAL)
      sprintf("%s: 이 트랙의 TRAIN 에서는 유전자 수준 예후 신호가 재현되지 않음 (반분 θ̂ r 중앙값 %.3f < %.2f). S · R 티어는 결과대로 보고하되 생존 마커 주장은 하지 않음",
              T2$TRACK, .t2_rmed, T2$SIGNAL_R) else
      sprintf("%s: 유전자 수준 예후 신호 재현 (반분 θ̂ r 중앙값 %.3f · Spearman–Brown %.3f · ρ_split %s · 순열 P %s)",
              T2$TRACK, .t2_rmed, stats::median(T2_HALF$Spearman_Brown, na.rm = TRUE),
              if (is.finite(.t2_obs_med)) sprintf("%.3f", .t2_obs_med) else "NA",
              if (is.finite(.t2_perm_p)) sprintf("%.4f", .t2_perm_p) else "NA")
    message("   [2ND-TIER] 트랙 판정 — ", .t2_stmt)

    ## ── [10] 저장 — 마스터 랭킹(하류 호환) · S9t 티어 리스트 묶음 · 그림 ──────────────────────────────
    write_xlsx(final_master_ranking, file.path(tourn_dir, "00_FINAL_META_MASTER_RANKING.xlsx"))
    T2_FORM_TAB <- data.frame(Gene = final_master_ranking$Gene, Master_Rank = final_master_ranking$Master_Rank,
                              Tier = final_master_ranking$Tier, d1_N_to_P = final_master_ranking$d1_N_to_P,
                              d2_P_to_R = final_master_ranking$d2_P_to_R, Trajectory_Class = final_master_ranking$Trajectory_Class,
                              round(T2_RAW[match(final_master_ranking$Gene, rownames(T2_RAW)), , drop = FALSE], 5),
                              check.names = FALSE, stringsAsFactors = FALSE)
    T2_SUMMARY <- data.frame(
      Item = c("Track", "Version", "Spec", "Gatekeeper_Mode", "Candidates (Gatekeeper passed)", "Gatekeeper input (BH m)",
               "Tier S (Cox BH < 0.05)", "Tier R (half-sample reproducible)", "Tier C (prognostic evidence not established)",
               "Half-sample pairs (halves)", "Top-k per half (k)", "Chance selection rate k/n", "R thresholds",
               "Split-half r (theta) median", "Split-half r 5% / 95%", "Spearman-Brown median", "Unsigned -log10 p split-half r median",
               "rho_split median", "rho_split permutation P", "Track statement", "Survival cohort", "Context", "Reference pool",
               "Cox engine", "Seconds"),
      Value = c(T2$TRACK, "261026q", T2$SPEC, gatekeeper_mode, nrow(final_master_ranking),
                if ("BH_m" %in% colnames(surv_check_df)) as.character(surv_check_df$BH_m[1]) else as.character(nrow(surv_check_df)),
                .t2_nt["S"], .t2_nt["R"], .t2_nt["C"], sprintf("%d (%d)", T2$N_PAIR, 2L * T2$N_PAIR), T2_K,
                sprintf("%.3f", T2_K / nrow(final_master_ranking)), sprintf("freq >= %.2f & HR direction agreement >= %.2f", T2$FREQ_MIN, T2$DIR_MIN),
                sprintf("%.4f", .t2_rmed),
                sprintf("%.4f / %.4f", stats::quantile(T2_HALF$r_signed, 0.05, na.rm = TRUE), stats::quantile(T2_HALF$r_signed, 0.95, na.rm = TRUE)),
                sprintf("%.4f", stats::median(T2_HALF$Spearman_Brown, na.rm = TRUE)), sprintf("%.4f", stats::median(T2_HALF$r_unsigned, na.rm = TRUE)),
                if (is.finite(.t2_obs_med)) sprintf("%.4f", .t2_obs_med) else "NA",
                if (is.finite(.t2_perm_p)) sprintf("%.4f", .t2_perm_p) else "NA", .t2_stmt,
                sprintf("%s · samples %d · patients %d · events %d (first sample per patient %d)", T2_COHORT$Group, T2_COHORT$Samples,
                        T2_COHORT$Patients, T2_COHORT$Events_Samples, T2_COHORT$Events_Patients_First),
                if (has_3way) "3-way (N/P/R)" else "2-class (eR = eP, d2 = 0)", sprintf("%d genes", length(T2_REF)), T2_COX_ENGINE,
                sprintf("%.0f", as.numeric(difftime(Sys.time(), .t2_t_start, units = "secs")))),
      stringsAsFactors = FALSE)
    T2_LIMITS <- data.frame(
      Item = c("생존 코호트 크기", "유전자 수준 예후 신호", "후보 집합", if (T2$FAMILY == "GBM")
        c("외부 생존 검증", "정상 조직", "어레이 코호트") else c("데이터 출처", "정상 조직", "재발 표본")),
      Statement = c(sprintf("%s · 표본 %d · 환자 %d · 사건 %d (환자 첫 표본 %d)", T2_COHORT$Group, T2_COHORT$Samples, T2_COHORT$Patients,
                            T2_COHORT$Events_Samples, T2_COHORT$Events_Patients_First),
                    sprintf("반분 θ̂ r 중앙값 %.3f — %s", .t2_rmed, if (T2_SIGNAL) "재현됨" else "재현 안 됨 (생존 마커 주장 불가)"),
                    sprintf("후보는 1차 ML 이 분류 대비(%s)로 고른 유전자다 — 생존 근거가 아니라 질병 상태 구분으로 선별된 집합 안의 BH (m = %s)",
                            T2$TRACK, if ("BH_m" %in% colnames(surv_check_df)) surv_check_df$BH_m[1] else nrow(surv_check_df)),
                    if (T2$FAMILY == "GBM")
                      c("외부 생존 검증은 N-P(원발)만 가능하고 표본이 작다. 외부 재발 생존 코호트는 없다",
                        "정상 조직 표본이 적고 공급 코호트가 군과 교락된다 (원발 기준 정렬로 라벨 주입은 막았으나, 원발이 없어 정렬할 수 없는 정상 코호트 cgga_norm 은 제외)",
                        "어레이 코호트는 순위 기반 탐색적 검증만 가능 (EXPLORATORY)") else
                      c("TCGA 단일 컨소시엄 — 코호트 간 재현성을 볼 수 없고 독립 외부 코호트가 없거나 제한적",
                        "Normal 은 종양 인접 조직이다",
                        sprintf("재발 표본 %d개 (하한 %d) — N-R · P-R 트랙이 제한된다", .t2_nrec, .t2_minrec))),
      stringsAsFactors = FALSE)
    T2_NOTES <- data.frame(
      Column = c("Master_Rank", "Tier", "Tier_Rank", "Final_Master_Score", "HR · P_Value · Cox_adjP", "Selection_Freq",
                 "Direction_Consistency", "N_Halves_Selected", "RF_Rank", "d1_N_to_P · d2_P_to_R", "Trajectory_Class", "Risk_Aligned_Effect"),
      Meaning = c("전체 순위 S → R → C (티어 안 정렬 규칙 적용)", "S 통계적 · R 재현 · C 후보(예후 근거 미확립)", "티어 안 순위",
                  "1 − (Master_Rank − 1)/n — 순위와 단조인 호환용 값 (점수가 아니다 · 하류 정렬용)",
                  "전체 TRAIN 단변량 Cox (Gatekeeper 와 같은 코호트 · 표본 단위) · BH 는 Gatekeeper 입력 후보 안",
                  sprintf("반표본 %d개 중 Cox p 상위 %d 에 든 비율", 2L * T2$N_PAIR, T2_K),
                  "선정된 반표본에서 β 부호가 전체 TRAIN β 부호와 같은 비율", "선정된 반표본 수",
                  "1차 ML(Gatekeeper 이전 RF 중요도) 순위 — C 티어 정렬 기준",
                  "3-way 그룹 평균 차 (log2) — N→P, P→R", "경계 ±0.3 log2 의 9칸 유형 (Script 10 비단조 패턴과 같은 경계)",
                  "sign(logFC) × β × SD(발현) — 양수 = 발현 변화 방향이 위험 증가와 같다"),
      stringsAsFactors = FALSE)
    write_xlsx(list(Summary = T2_SUMMARY, Tier_List = final_master_ranking, Trajectory_Formulas = T2_FORM_TAB,
                    Track_Signal_Halves = T2_HALF, Association = T2_ASSOC, Data_Limits = T2_LIMITS, Column_Notes = T2_NOTES),
               file.path(tourn_dir, "S9t_2ndTier_TierList.xlsx"))
    second_tier <- list(settings = T2, summary = T2_SUMMARY, tier_list = final_master_ranking, formulas = T2_FORM_TAB,
                        halves = T2_HALF, association = T2_ASSOC, association_null = .t2_null, data_limits = T2_LIMITS,
                        selection = list(SEL = .t2_SA$SEL, AGR = .t2_SA$AGR, k = T2_K), statement = .t2_stmt,
                        reference_pool = T2_REF, cohort = T2_COHORT, gatekeeper_mode = gatekeeper_mode)
    message("✅ [2ND-TIER] 00_FINAL_META_MASTER_RANKING.xlsx (티어 순 · 하류 호환) · S9t_2ndTier_TierList.xlsx 저장")

    tryCatch({
      .t2_pd <- head(final_master_ranking, 20)
      .t2_pd$Gene_f <- factor(.t2_pd$Gene, levels = rev(.t2_pd$Gene)); .t2_pd$Tier <- factor(.t2_pd$Tier, levels = c("S", "R", "C"))
      p_master <- ggplot(.t2_pd, aes(x = Gene_f, y = -log10(P_Value), fill = Tier)) +
        geom_col(color = "black", width = 0.7) +
        geom_text(aes(label = sprintf("%.2f", Selection_Freq)), hjust = -0.15, size = 3) +
        coord_flip() + scale_fill_manual(values = c(S = "#B2182B", R = "#EF8A62", C = "#BABABA"), drop = FALSE) +
        theme_bw() +
        labs(title = sprintf("2nd tier: tier list (%s) - top 20 by Master_Rank", T2$TRACK),
             subtitle = sprintf("S = Cox BH<0.05 | R = half-sample freq>=%.1f & direction>=%.1f (k=%d) | C = RF order | label = selection freq",
                                T2$FREQ_MIN, T2$DIR_MIN, T2_K),
             x = "Gene (Master_Rank order)", y = "-log10 Cox P (full TRAIN)")
      save_triple_combo(p_master, tourn_dir, "00_FINAL_META_MASTER_BARPLOT", width = 8, height = 8)
    }, error = function(e) message("   ⚠️ [2ND-TIER] 티어 그림 생략: ", conditionMessage(e)))
    rm(.t2_thA, .t2_thB, .t2_yA, .t2_yB)
    message(sprintf("\n✅ [2ND-TIER 261026q] Tier list finished (%.1f분)", as.numeric(difftime(Sys.time(), .t2_t_start, units = "mins"))))
  }
  
  
  message("\n=========================================================================")
  message("### [PART 2.5] Extracting Voting Method Differences (Hard vs Soft) ###")
  message("=========================================================================")
  
  # 1. 앙상블 결과만 추출 및 데이터 정제
  if(exists("results_log") && exists("tourn_dir")) {
    ens_results <- results_log %>% 
      filter(Family == "Ensemble") %>%
      mutate(
        # 모델명에서 Base Pool 이름만 깔끔하게 추출 (예: "1_The_Elites")
        Base_Pool = stringr::str_extract(Model, "(?<=\\[).*(?=_Soft|_Hard)"),
        # Clf 컬럼에 들어있는 보팅 방식 추출
        Voting_Method = factor(Clf, levels = c("Hard_Voting", "Soft_Simple", "Soft_Weighted"))
      )
    
    if(nrow(ens_results) > 0) {
      message("   -> Generating Voting Method Comparison Data...")
      
      # 2. 엑셀 저장을 위한 Wide Format 변환 (AUC, Sens, Spec 각각)
      auc_wide <- ens_results %>%
        dplyr::select(Base_Pool, Voting_Method, AUC) %>%
        pivot_wider(names_from = Voting_Method, values_from = AUC, names_prefix = "AUC_")
      
      sens_wide <- ens_results %>%
        dplyr::select(Base_Pool, Voting_Method, Sens) %>%
        pivot_wider(names_from = Voting_Method, values_from = Sens, names_prefix = "Sens_")
      
      # 데이터 병합 (Base Pool 기준으로 한 눈에 보기 좋게)
      voting_comparison_df <- auc_wide %>%
        left_join(sens_wide, by = "Base_Pool")
      
      # 엑셀 저장
      excel_list_voting <- list(
        "Summary_by_Voting" = voting_comparison_df,
        "Raw_Ensemble_Stats" = ens_results %>% dplyr::select(Model, Base_Pool, Voting_Method, AUC, Sens, Spec, Complexity)
      )
      writexl::write_xlsx(excel_list_voting, file.path(tourn_dir, "Ensemble_Voting_Method_Comparison.xlsx"))
      message("   -> ✅ Saved: Ensemble_Voting_Method_Comparison.xlsx")
      
      # 3. 시각화: Dotplot + Line (Interaction Plot)
      message("   -> Drawing Voting Method Dotplot...")
      
      p_voting <- ggplot(ens_results, aes(x = Voting_Method, y = AUC, color = Base_Pool, group = Base_Pool)) +
        geom_point(size = 4, alpha = 0.8) +
        geom_line(size = 1.2, alpha = 0.5) + # 같은 Base Pool끼리 선으로 연결하여 트렌드 확인
        geom_text_repel(aes(label = round(AUC, 3)), size = 3, show.legend = FALSE, box.padding = 0.5) +
        scale_color_brewer(palette = "Set1") +
        theme_bw() +
        labs(
          title = "Ensemble Performance by Voting Method",
          subtitle = "Tracking AUC changes across Hard Voting, Soft Simple, and Soft Weighted",
          x = "Voting Strategy",
          y = "AUC Score",
          color = "Base Model Pool"
        ) +
        theme(
          axis.text.x = element_text(size = 11, face = "bold"),
          legend.position = "bottom",
          legend.title = element_text(face = "bold")
        )
      
      # 플롯 저장
      ggsave(file.path(tourn_dir, "Plot_Voting_Method_Comparison.jpg"), p_voting, width = 9, height = 7, dpi = 300)
      ggsave(file.path(tourn_dir, "Plot_Voting_Method_Comparison.pdf"), p_voting, width = 9, height = 7)
      message("   -> ✅ Saved: Plot_Voting_Method_Comparison (JPG/PDF)")
      
    } else {
      message("   !! Warning: No Ensemble models found in results_log.")
    }
  } else {
    message("   !! Error: 'results_log' or 'tourn_dir' not found. Please run this after Script 5 Part 2.")
  }
  
  ### ======================================================================================= ###
  ### [Add-on Patch 2 & 3] Extracting Biomarkers List & Unified Feature Importance
  ### ======================================================================================= ###
  
  message("\n=========================================================================")
  message("### [PART 2.6] Advanced Ensemble Biomarker & Importance Extraction ###")
  message("=========================================================================")
  
  if(exists("feature_lists") && exists("results_log") && exists("tourn_dir")) {
    
    # -------------------------------------------------------------------------
    # 1. 앙상블 및 투표 방식별 상세 바이오마커 리스트 추출 (Patch 2)
    # -------------------------------------------------------------------------
    ens_models <- grep("Ens \\[", results_log$Model, value=TRUE)
    
    if(length(ens_models) > 0) {
      message("   -> 1. Generating Biomarker Lists for each Voting Method...")
      
      # 🟢 [수정됨] 엑셀 저장용 데이터 프레임 (32,000자 초과 시 잘라내기 적용)
      # 🟢 [수정됨] 엑셀 저장용 데이터 프레임 (32,000자 초과 시 잘라내기 적용)
      biomarker_df <- data.frame(
        Model_Name = ens_models,
        Base_Pool = stringr::str_extract(ens_models, "(?<=\\[).*(?=_Soft|_Hard)"),
        Voting_Method = stringr::str_extract(ens_models, "SoftSimple|SoftWeight|HardVote"),
        Total_Genes_Used = sapply(ens_models, function(m) length(feature_lists[[m]])),
        Biomarkers_List = sapply(ens_models, function(m) {
          full_str <- paste(feature_lists[[m]], collapse=", ")
          if (nchar(full_str) > 32000) {
            # 32,000자 이상이면 잘라내고 표시 (Excel 셀 제한 우회)
            return(paste0(stringr::str_trunc(full_str, 32000, "right"), " [TRUNCATED]"))
          } else {
            return(full_str)
          }
        })
      ) %>% arrange(Base_Pool, Voting_Method)
      
      # 엑셀 저장 후 추가: 전체 리스트를 별도 RDS 파일로 저장
      saveRDS(feature_lists, file.path(tourn_dir, "Ensemble_Voting_Biomarkers_Full_List.rds"))
      message("   -> ✅ Full gene lists saved as RDS for complete data recovery.")
      
      writexl::write_xlsx(biomarker_df, file.path(tourn_dir, "Ensemble_Voting_Biomarkers_List.xlsx"))
      message("   -> ✅ Saved: Ensemble_Voting_Biomarkers_List.xlsx")
    }
    
    # -------------------------------------------------------------------------
    # 2. 앙상블 구성 모델(Composition) 및 고유 Feature Importance 추출 (Patch 3)
    # -------------------------------------------------------------------------
    if(exists("pool_elites")) {
      message("   -> 2. Calculating Unified Feature Importance for Base Pools...")
      
      pool_composition <- data.frame(
        Base_Pool = c(
          rep("1_The_Elites", length(pool_elites)),
          rep("2_Diverse_LinClf", length(pool_diverse)),
          rep("3_FS_Diverse_Linear", length(pool_fs_diverse)),
          rep("4_Simplicity_Linear", length(pool_simple))
        ),
        Included_Base_Model = c(pool_elites, pool_diverse, pool_fs_diverse, pool_simple)
      )
      
      pools_list <- list(
        "1_The_Elites" = pool_elites,
        "2_Diverse_LinClf" = pool_diverse,
        "3_FS_Diverse_Linear" = pool_fs_diverse,
        "4_Simplicity_Linear" = pool_simple
      )
      
      all_pools_importance <- list()
      all_pools_importance[["00_Composition"]] <- pool_composition
      
      for(pool_name in names(pools_list)) {
        pool_models <- pools_list[[pool_name]]
        pool_genes <- unique(unlist(feature_lists[pool_models])) 
        
        if(length(pool_genes) >= 2) {
          # 풀(Pool)에 포함된 유전자를 모아 중요도 평가용 RF 모델 학습
          tmp_dat <- ml_dat[, c(pool_genes, "Group")]
          
          #  [PATCH] 쓰리웨이 마스터와 동일한 K-Fold 동적 할당 및 트리 개수(ntree=300) 적용
          val_ctrl_surrogate <- trainControl(method = "cv", number = cv_folds, classProbs = TRUE, summaryFunction = twoClassSummary)
          
          set.seed(123)
          fit_rf_surrogate <- tryCatch(train(Group ~ ., data=tmp_dat, method="rf", trControl=val_ctrl_surrogate, metric="ROC", ntree=300), error=function(e) NULL)
          
          if(!is.null(fit_rf_surrogate)) {
            imp_df <- varImp(fit_rf_surrogate)$importance %>% 
              rownames_to_column("Gene") %>% 
              arrange(desc(Overall))
            
            all_pools_importance[[pool_name]] <- imp_df
            
            # 중요도 Barplot 생성 (상위 20개)
            plot_df <- head(imp_df, 20)
            p_bar <- ggplot(plot_df, aes(x = reorder(Gene, Overall), y = Overall, fill = Overall)) + 
              geom_bar(stat = "identity", width=0.7, color="black", linewidth=0.2) + 
              coord_flip() + 
              scale_fill_viridis_c(option = "turbo") + 
              theme_bw() + 
              labs(
                title = paste("Ensemble Feature Importance:", pool_name), 
                subtitle = paste("Combined from", length(pool_models), "Base Models | Total Genes:", length(pool_genes)), 
                x = "Gene", 
                y = "Importance Score (0-100)"
              ) + 
              theme(legend.position = "none", plot.title = element_text(face="bold"))
            
            save_triple_combo(p_bar, tourn_dir, paste0("Ensemble_Importance_Barplot_", pool_name), width=7, height=8)
          }
        }
      }
      
      writexl::write_xlsx(all_pools_importance, file.path(tourn_dir, "Ensemble_Composition_and_Importance.xlsx"))
      message("   -> ✅ Saved: Ensemble_Composition_and_Importance.xlsx and Barplots")
    }
    
  } else {
    message("   !! Error: Variables not found. Please run this after Script 5 Part 2.")
  }
  
  message("\n=========================================================================")
  message("### [PART 2.7 & 2.8 INTEGRATED PATCH] Composition & Voting Importance ###")
  message("=========================================================================")
  
  # 필수 패키지 로드
  library(ggplot2)
  library(tidyr)
  library(dplyr)
  library(gridExtra)
  library(grid)
  library(writexl)
  
  # -------------------------------------------------------------------------
  # 1. 앙상블 구성 모델 상세 정보 추출 (Excel 저장 및 Table Plot 생성)
  # -------------------------------------------------------------------------
  message("-> 1. Generating Ensemble Composition Summary (Plot & Excel)...")
  
  # 풀(Pool) 구성 데이터 정렬 및 결합 (존재하는 풀만 동적으로 매핑)
  comp_list <- list()
  if(exists("pool_elites")) comp_list[["1. The Elites (Top 5 Linear)"]] <- pool_elites
  if(exists("pool_diverse")) comp_list[["2. Diverse Linear (Best per Type)"]] <- pool_diverse
  if(exists("pool_fs_diverse")) comp_list[["3. FS Diverse Linear (Best per FS)"]] <- pool_fs_diverse
  if(exists("pool_simple")) comp_list[["4. Simplicity Linear (Fewest Features)"]] <- pool_simple
  
  if(length(comp_list) > 0) {
    # 데이터프레임화
    comp_df <- data.frame(
      Ensemble_Pool = rep(names(comp_list), lengths(comp_list)),
      Base_Model = unlist(comp_list),
      row.names = NULL
    )
    
    # 각 Base Model의 개별 성능(AUC, Sens, Spec) 정보 병합
    comp_df_detailed <- comp_df %>%
      left_join(results_log %>% dplyr::select(Model, AUC, Sens, Spec),
                by = c("Base_Model" = "Model")) %>%
      mutate(AUC = round(AUC, 3),
             Sens = round(Sens, 3),
             Spec = round(Spec, 3)) %>%
      dplyr::rename(`Ensemble Group` = Ensemble_Pool,
                    `Included Base Model` = Base_Model)
    
    # [NEW] 엑셀 파일로 저장
    write_xlsx(list("Composition_Details" = comp_df_detailed), 
               file.path(tourn_dir, "Ensemble_Composition_Details.xlsx"))
    message("   -> ✅ Excel Saved: Ensemble_Composition_Details.xlsx")
    
    # 테이블 시각화 테마 설정
    tt <- ttheme_default(
      core = list(bg_params = list(fill = c("#F4FAFE", "#FFFFFF"), col = "grey90"),
                  fg_params = list(fontsize = 10, hjust = 0, x = 0.05)),
      colhead = list(bg_params = list(fill = "#4981BF", col = "grey90"),
                     fg_params = list(col = "white", fontface = "bold", fontsize = 11))
    )
    
    # Table Grob 생성 및 저장
    table_grob <- tableGrob(comp_df_detailed, rows = NULL, theme = tt)
    title <- textGrob("Ensemble Pool Composition & Base Model Performance", 
                      gp = gpar(fontsize = 14, fontface = "bold"))
    padding <- unit(1, "line")
    
    final_table_plot <- arrangeGrob(
      title, table_grob, nrow = 2, 
      heights = unit.c(grobHeight(title) + padding, grobHeight(table_grob) + padding)
    )
    
    ggsave(file.path(tourn_dir, "Plot_Ensemble_Composition_Table.jpg"), final_table_plot, width = 10, height = 7, bg = "white", dpi=300)
    ggsave(file.path(tourn_dir, "Plot_Ensemble_Composition_Table.pdf"), final_table_plot, width = 10, height = 7, bg = "white")
    message("   -> ✅ Plot Saved: Plot_Ensemble_Composition_Table (JPG/PDF)")
  }
  
  # -------------------------------------------------------------------------
  # 2. 투표 방식별 바이오마커 중요도 비교 시각화
  # -------------------------------------------------------------------------
  message("-> 2. Calculating Voting Method Biomarker Importance...")
  
  plot_voting_imp <- function(pool_name, base_models, ml_dat) {
    valid_preds <- data.frame(obs = ml_dat$Group)
    
    # 각 단일 모델의 확률 추출
    for(m in base_models) {
      if(!is.null(top_model_objs[[m]])) {
        valid_preds[[m]] <- predict(top_model_objs[[m]], ml_dat[, c(feature_lists[[m]], "Group")], type="prob")[, "Case"]
      }
    }
    
    base_cols <- setdiff(colnames(valid_preds), "obs")
    if(length(base_cols) < 2) return(NULL)
    
    # 3가지 투표 방식 점수 계산
    p_mat <- valid_preds[, base_cols]
    score_simp <- rowMeans(p_mat, na.rm=TRUE) 
    
    aucs <- sapply(base_cols, function(m) results_log$AUC[results_log$Model == m][1])
    weights <- aucs / sum(aucs)
    score_wt <- as.numeric(as.matrix(p_mat) %*% weights) 
    
    score_hard <- rowMeans(p_mat > 0.5, na.rm=TRUE) 
    
    # 풀 유전자와 예측 점수 간의 상관계수 산출
    pool_genes <- unique(unlist(feature_lists[base_cols]))
    expr_pool <- ml_dat[, pool_genes]
    
    imp_df <- data.frame(Gene = pool_genes)
    imp_df$Soft_Simple <- abs(cor(expr_pool, score_simp)[,1])
    imp_df$Soft_Weighted <- abs(cor(expr_pool, score_wt)[,1])
    imp_df$Hard_Vote <- abs(cor(expr_pool, score_hard)[,1])
    
    # Top 20 필터링 및 시각화 포맷 변환
    imp_df$Mean_Imp <- rowMeans(imp_df[, 2:4])
    top_df <- imp_df %>% arrange(desc(Mean_Imp)) %>% head(20) %>% dplyr::select(-Mean_Imp)
    plot_df <- top_df %>% pivot_longer(cols = -Gene, names_to = "Voting_Method", values_to = "Importance")
    
    # Barplot 그리기
    p <- ggplot(plot_df, aes(x = reorder(Gene, Importance), y = Importance, fill = Voting_Method)) +
      geom_bar(stat = "identity", width=0.7, color="black", linewidth=0.2) +
      coord_flip() +
      scale_fill_manual(values = c("Hard_Vote"="#E41A1C", "Soft_Simple"="#377EB8", "Soft_Weighted"="#4DAF4A")) +
      theme_bw() +
      labs(title = paste("Biomarker Importance by Voting Method:", pool_name),
           subtitle = "Correlation between Gene Expression and Ensemble Voting Probability",
           x = "Gene", y = "Importance (Absolute Correlation)") +
      theme(legend.position = "bottom", legend.title = element_blank(),
            plot.title = element_text(face="bold"))
    
    ggsave(file.path(tourn_dir, paste0("Voting_Method_Imp_Comparison_", pool_name, ".jpg")), p, width = 8, height = 8, dpi=300)
    message(paste("   -> ✅ Plot Saved: Voting_Method_Imp_Comparison_", pool_name, ".jpg"))
  }
  
  # 존재하는 모든 앙상블 그룹에 대해 중요도 비교 플롯 일괄 생성
  if(exists("pool_elites")) plot_voting_imp("1_The_Elites", pool_elites, ml_dat)
  if(exists("pool_diverse")) plot_voting_imp("2_Diverse_LinClf", pool_diverse, ml_dat)
  if(exists("pool_fs_diverse")) plot_voting_imp("3_FS_Diverse_Linear", pool_fs_diverse, ml_dat)
  if(exists("pool_simple")) plot_voting_imp("4_Simplicity_Linear", pool_simple, ml_dat)
  
  message("\n✅ [통합 패치 완료] 엑셀, 표 이미지, 투표방식별 바플롯이 모두 생성되었습니다!")
  
  # -------------------------------------------------------------------------
  # [추가할 부분] 앙상블 및 투표 방식별 상세 데이터 추출 (Excel)
  # -------------------------------------------------------------------------
  message("-> Extracting Detailed Ensemble Biomarkers & Voting Stats (Excel)...")
  
  # 현재 모드 이름 확인 (3-Way 환경 대응)
  current_mode <- if(exists("mode_name")) mode_name else "Current_Track"
  ens_models <- grep("Ens \\[", results_log$Model, value=TRUE)
  
  if(length(ens_models) > 0) {
    
    library(dplyr)
    library(tidyr)
    library(writexl)
    library(stringr)
    
    # 🟢 [수정됨] 32,000자 초과 시 잘라내기 적용
    biomarker_df <- data.frame(
      Model_Name = ens_models,
      Base_Pool = stringr::str_extract(ens_models, "(?<=\\[).*(?=_Soft|_Hard)"),
      Voting_Method = stringr::str_extract(ens_models, "SoftSimple|SoftWeight|HardVote"),
      Total_Genes_Used = sapply(ens_models, function(m) length(feature_lists[[m]])),
      Biomarkers_List = sapply(ens_models, function(m) {
        full_str <- paste(feature_lists[[m]], collapse=", ")
        if (nchar(full_str) > 32000) {
          return(paste0(stringr::str_trunc(full_str, 32000, "right"), " [TRUNCATED]"))
        } else {
          return(full_str)
        }
      })
    ) %>% arrange(Base_Pool, Voting_Method) 
    
    write_xlsx(biomarker_df, file.path(tourn_dir, paste0("Ensemble_Voting_Biomarkers_List_", current_mode, ".xlsx")))
    
    # 🟢 [엑셀 2] 앙상블 투표방식별 성능(AUC/Sens/Spec) 비교표 저장
    ens_results <- results_log %>% filter(Family == "Ensemble") %>%
      mutate(Base_Pool = stringr::str_extract(Model, "(?<=\\[).*(?=_Soft|_Hard)"),
             Voting_Method = factor(Clf, levels = c("Hard_Voting", "Soft_Simple", "Soft_Weighted")))
    
    auc_wide <- ens_results %>% dplyr::select(Base_Pool, Voting_Method, AUC) %>% 
      pivot_wider(names_from = Voting_Method, values_from = AUC, names_prefix = "AUC_")
    sens_wide <- ens_results %>% dplyr::select(Base_Pool, Voting_Method, Sens) %>% 
      pivot_wider(names_from = Voting_Method, values_from = Sens, names_prefix = "Sens_")
    
    voting_comparison_df <- auc_wide %>% left_join(sens_wide, by = "Base_Pool")
    
    write_xlsx(list("Summary_by_Voting" = voting_comparison_df, 
                    "Raw_Ensemble_Stats" = ens_results %>% dplyr::select(Model, Base_Pool, Voting_Method, AUC, Sens, Spec, Complexity)), 
               file.path(tourn_dir, paste0("Ensemble_Voting_Method_Comparison_", current_mode, ".xlsx")))
    
    message(paste("   -> ✅ Excel files successfully generated for:", current_mode))
  } else {
    message("   !! No ensemble models found to extract.")
  }
  
  message("\n=========================================================================")
  message("### [PART 3] Sensitivity Analysis: Venn & Importance Heatmap ###")
  message("=========================================================================")
  
  if(exists("pool_elites") && requireNamespace("ggVennDiagram", quietly = TRUE)) {
    library(ggVennDiagram)
    venn_lists <- list("Elites" = unique(unlist(feature_lists[pool_elites])), "Diverse" = unique(unlist(feature_lists[pool_diverse])), "FS_Diverse" = unique(unlist(feature_lists[pool_fs_diverse])), "Simplicity" = unique(unlist(feature_lists[pool_simple])))
    venn_lists <- venn_lists[sapply(venn_lists, length) > 0]
    if(length(venn_lists) >= 2) {
      p_venn <- ggVennDiagram(venn_lists, label_alpha = 0) + scale_fill_gradient(low = "#F4FAFE", high = "#E41A1C") + theme_void() + labs(title = "Biomarker Overlap Across 4 Ensemble Flavors")
      ggsave(file.path(tourn_dir, "Alternative_Ensembles_Venn_Diagram.jpg"), p_venn, width = 9, height = 7)
    }
  }
  
  # --- [Script 5 Patch] 벤 다이어그램 상세 유전자 리스트 엑셀 추출 ---
  message("\n--- Extracting Detailed Venn Diagram Lists ---")
  library(writexl)
  library(dplyr)
  library(stringr)
  
  # 1. 벤 다이어그램을 그렸던 리스트(venn_lists)가 있는지 확인
  if(exists("feature_lists") && exists("pool_elites")) {
    
    # 그룹별 유전자 리스트 재구성
    venn_lists <- list(
      "Elites" = unique(unlist(feature_lists[pool_elites])),
      "Diverse" = unique(unlist(feature_lists[pool_diverse])),
      "FS_Diverse" = unique(unlist(feature_lists[pool_fs_diverse])),
      "Simplicity" = unique(unlist(feature_lists[pool_simple]))
    )
    venn_lists <- venn_lists[sapply(venn_lists, length) > 0]
    
    # 2. 모든 유전자 모으기
    all_venn_genes <- unique(unlist(venn_lists))
    
    # 3. 데이터프레임 생성 (어느 그룹에 속하는지 TRUE/FALSE 체크)
    venn_df <- data.frame(Gene = all_venn_genes)
    for(grp in names(venn_lists)) {
      venn_df[[grp]] <- venn_df$Gene %in% venn_lists[[grp]]
    }
    
    # 4. 교집합 영역(Region) 이름 만들기 (예: Elites & Diverse)
    venn_df$Region <- apply(venn_df[, -1], 1, function(row) {
      paste(names(row)[row], collapse = " & ")
    })
    
    # 5. 통계 요약 및 엑셀 리스트 분할
    region_stats <- venn_df %>% group_by(Region) %>% count() %>% arrange(desc(n))
    
    excel_list <- list()
    excel_list[["00_Summary_Stats"]] <- region_stats
    excel_list[["01_Full_Matrix"]] <- venn_df
    
    # 각 교집합 구역별로 시트 쪼개기
    for(reg in unique(venn_df$Region)) {
      sheet_name <- gsub(" & ", "_", reg)
      # 엑셀 시트 이름 길이 제한(31자) 안전 처리
      sheet_name <- str_trunc(sheet_name, 31, "right", ellipsis = "")
      excel_list[[sheet_name]] <- venn_df %>% filter(Region == reg) %>% dplyr::select(Gene)
    }
    
    # 6. 엑셀 저장
    out_file <- file.path(tourn_dir, "Detailed_Alternative_Ensembles_Venn.xlsx")
    write_xlsx(excel_list, out_file)
    
    message("✅ 벤 다이어그램 상세 유전자 엑셀 저장 완료!")
    message(paste("-> 파일 위치:", out_file))
    
  } else {
    message("!! 에러: Script 5의 데이터(feature_lists)가 메모리에 없습니다. Script 5를 먼저 실행해주세요.")
  }
  
  importance_list <- list() 
  if(exists("het_models") && exists("top_model_objs")) {
    all_genes_imp <- data.frame(Gene = character())
    for(i in 1:nrow(het_models)) {
      m_name <- het_models$Model[i]; m_fam <- het_models$Family[i]; m_obj <- top_model_objs[[m_name]]
      if(!is.null(m_obj)) {
        tryCatch({
          imp_obj <- varImp(m_obj, scale = TRUE); imp_df <- imp_obj$importance %>% rownames_to_column("Gene")
          if(!"Overall" %in% colnames(imp_df)) colnames(imp_df)[2] <- "Overall"
          imp_df <- imp_df %>% dplyr::select(Gene, Overall) %>% arrange(desc(Overall))
          
          safe_name <- paste0(m_fam, "_", stringr::str_trunc(gsub("[^[:alnum:]]", "", m_name), 15, "right", ""))
          importance_list[[safe_name]] <- imp_df
          
          plot_df <- head(imp_df, 20)
          p_bar <- ggplot(plot_df, aes(x = reorder(Gene, Overall), y = Overall, fill = Overall)) + geom_bar(stat = "identity", width=0.7) + coord_flip() + scale_fill_viridis_c(option = "magma") + theme_bw() + labs(title = paste("Top Markers:", m_fam, "Family"), subtitle = m_name, x = "Gene", y = "Importance (0-100)") + theme(legend.position = "none")
          save_triple_combo(p_bar, tourn_dir, paste0("Alt_Imp_Barplot_", safe_name), width=7, height=8)
          
          colnames(imp_df)[2] <- safe_name
          all_genes_imp <- if(nrow(all_genes_imp) == 0) imp_df else full_join(all_genes_imp, imp_df, by="Gene")
        }, error = function(e) NULL)
      }
    }
    if(length(importance_list) > 0) write_xlsx(importance_list, file.path(tourn_dir, "Alternative_Models_Importance_Rankings.xlsx"))
    
    if(nrow(all_genes_imp) > 0) {
      all_genes_imp[is.na(all_genes_imp)] <- 0; all_genes_imp$Total_Imp <- rowSums(all_genes_imp[, -1], na.rm=TRUE)
      plot_df <- all_genes_imp %>% arrange(desc(Total_Imp)) %>% head(35) %>% dplyr::select(-Total_Imp)
      imp_mat <- plot_df %>% column_to_rownames("Gene") %>% as.matrix()
      tryCatch({
        pdf(file.path(tourn_dir, "Alternative_Models_Importance_Heatmap.pdf"), width = 8, height = 10)
        pheatmap::pheatmap(imp_mat, scale = "none", cluster_cols = FALSE, cluster_rows = TRUE, color = viridis::viridis(100, option = "mako"), main = "Feature Importance Across ML Families", angle_col = 45, fontsize_row = 9)
        dev.off()
      }, error = function(e) NULL)
    }
  }
  
  # ==============================================================================
  # [A-2ND · 2ND-TIER 261026q] 2차 평가 도우미 — 2차 = 티어 리스트 전체 순위(Master_Rank) 상위 top_n · 동일 가중
  #   W_Class = sign(logFC) (그룹 분류 AUC) · W_Prog = sign(β) (예후 C-index — Paradox 유전자에서 W_Class 와 반대)
  #   잠금 검증(make_locked_bpwv_weights) · LOCO · 4.9 가 같은 규칙을 쓴다. 생존 코호트 = Gatekeeper 와 같은 군 · 환자당 1표본.
  #   구 하이브리드 가중(Final_Master_Score × sign(logFC))은 쓰지 않는다 — 가중 방식이 결과를 바꾸지 않았다 (구 4.9 실측 ±0.002 · 감사 §5.1)
  # ==============================================================================
  .bpwv_pair <- function(top_n = 20) {
    if (!exists("final_master_ranking") || is.null(final_master_ranking) || !nrow(final_master_ranking)) return(NULL)
    rk <- as.data.frame(final_master_ranking)
    if ("Master_Rank" %in% colnames(rk)) rk <- rk[order(rk$Master_Rank), , drop = FALSE]
    rk <- head(rk, min(top_n, nrow(rk)))
    for (.cn in c("logFC", "HR")) if (!.cn %in% colnames(rk)) rk[[.cn]] <- NA_real_
    .s <- function(x) { s <- sign(suppressWarnings(as.numeric(x))); s[!is.finite(s) | s == 0] <- 1; s }
    data.frame(Gene = as.character(rk$Gene), Safe = make.names(as.character(rk$Gene), unique = FALSE),
               Tier = if ("Tier" %in% colnames(rk)) as.character(rk$Tier) else NA_character_,
               W_Class = .s(rk$logFC), W_Prog = .s(log(suppressWarnings(as.numeric(rk$HR)))), stringsAsFactors = FALSE)
  }
  .bpwv_surv_group <- function() {
    g <- get0("COX_GROUP", ifnotfound = NULL)
    if (is.null(g) && exists("pri_surv_ml") && exists("meta") && "Sample" %in% colnames(meta))
      g <- unique(as.character(meta$Group[match(pri_surv_ml$Sample, meta$Sample)]))
    g <- g[!is.na(g)]
    if (!length(g)) "Primary" else g
  }
  ## 생존 코호트 틀: samples 중 생존 군 · 유효 생존 · 환자당 1샘플 → idx(samples 내 위치), t, e
  .bpwv_surv_frame <- function(md, samples) {
    md <- as.data.frame(md)
    if (!"Sample" %in% colnames(md)) md$Sample <- rownames(md)
    if (!all(c("OS_Time", "OS_Status", "Group") %in% colnames(md))) return(NULL)
    key <- function(x) gsub("\\.", "-", as.character(x))
    i <- match(key(samples), key(md$Sample))
    d <- data.frame(idx = seq_along(samples),
                    t = suppressWarnings(as.numeric(as.character(md$OS_Time[i]))),
                    e = suppressWarnings(as.numeric(as.character(md$OS_Status[i]))),
                    g = as.character(md$Group[i]), stringsAsFactors = FALSE)
    pc <- intersect(c("PatientID", "Patient_ID_short", "Patient_ID"), colnames(md))[1]
    d$p <- if (!is.na(pc)) as.character(md[[pc]][i]) else key(samples)
    d$p[is.na(d$p)] <- key(samples)[is.na(d$p)]
    d <- d[!is.na(d$g) & d$g %in% .bpwv_surv_group() & is.finite(d$t) & d$t > 0 & d$e %in% c(0, 1), , drop = FALSE]
    d[!duplicated(d$p), c("idx", "t", "e"), drop = FALSE]
  }
  .bpwv_c <- function(t, e, s) {
    ok <- is.finite(s)
    if (sum(e[ok]) < 1) return(NA_real_)
    tryCatch(unname(survival::concordance(survival::Surv(t[ok], e[ok]) ~ s[ok], reverse = TRUE)$concordance),
             error = function(err) NA_real_)
  }
  .bpwv_cindex <- function(md, samples, score, min_events = 10) {
    fr <- .bpwv_surv_frame(md, samples)
    if (is.null(fr) || sum(fr$e) < min_events) return(c(C = NA_real_, Events = if (is.null(fr)) 0 else sum(fr$e), N = if (is.null(fr)) 0 else nrow(fr)))
    c(C = .bpwv_c(fr$t, fr$e, as.numeric(score)[fr$idx]), Events = sum(fr$e), N = nrow(fr))
  }

  # =========================================================================
  # ### [PART 4] Multi-Metric Clinical Benchmarking (1st ML vs 2nd ML) ###
  # =========================================================================
  message("\n=========================================================================")
  message("### [PART 4] Clinical Benchmarking: Native Family vs 1st & 2nd ML ###")
  message("=========================================================================")
  
  # 1. The Elites 전용 중요도 플롯 생성 (1차 ML 대표)
  message("   ... Generating Dedicated Feature Importance Plot for ELITES ...")
  if(!exists("dir_ml")) dir_ml <- eval_dir
  if(exists("pool_elites")) {
    elite_genes <- unique(unlist(feature_lists[pool_elites]))
    if(length(elite_genes) >= 2) {
      tmp_elite_dat <- ml_dat[, c(elite_genes, "Group")]
      val_ctrl_elite <- trainControl(method = "cv", number = cv_folds, classProbs = TRUE, summaryFunction = twoClassSummary)
      set.seed(123)
      fit_elite_rf <- tryCatch(train(Group ~ ., data=tmp_elite_dat, method="rf", trControl=val_ctrl_elite, metric="ROC", ntree=300), error=function(e) NULL)
      
      if(!is.null(fit_elite_rf)) {
        elite_imp <- varImp(fit_elite_rf)$importance %>% rownames_to_column("Gene") %>% arrange(desc(Overall))
        write_xlsx(list(Elites_Importance = elite_imp), file.path(eval_dir, "00_The_Elites_Marker_Importance.xlsx"))
        
        plot_df_elite <- head(elite_imp, 20)
        p_elite_bar <- ggplot(plot_df_elite, aes(x = reorder(Gene, Overall), y = Overall, fill = Overall)) + 
          geom_bar(stat = "identity", width=0.7, color="black", linewidth=0.2) + coord_flip() + 
          scale_fill_viridis_c(option = "cividis") + theme_bw() + 
          labs(title = " The Elites Ensemble: Feature Importance ", subtitle = "Evaluated by Random Forest (Top 5 Models Combined)", x = "Gene", y = "Importance Score (0-100)") + 
          theme(legend.position = "none")
        save_triple_combo(p_elite_bar, eval_dir, "00_The_Elites_Importance_Barplot", width=7, height=8)
      }
    }
  }
  
  # 2. 벤치마킹을 위한 마커 세트 구성 (🚨 2차 ML BPWV 동시 참전)
  marker_sets <- list()
  # [A-4] 2차 유전자 집합 = 마스터 랭킹 상위 20 = 최종 후보 전체(후보 ≤ 20). 1차와 같은 집합이면 분류기
  #   벤치마크에서 같은 결과를 되풀이할 뿐이므로 뺀다. 2차의 검정은 4.8(선정 규칙 nested CV)에서 본다. [2ND-TIER 261026q]
  if(exists("final_master_ranking")) {
    .g2 <- head(final_master_ranking$Gene, 20)
    if (exists("final_genes") && setequal(.g2, head(final_genes, 20))) {
      message("   [A-4] 2차(티어 리스트 상위 20) 유전자 집합 = 1차와 동일 — 분류기 벤치마크에서 제외 (2차 검정은 4.8: 선정 규칙 nested CV)")
    } else marker_sets[["0_2nd_ML_BPWV_Final"]] <- .g2
  }
  if(exists("final_genes")) marker_sets[["1_1st_ML_Ensemble"]] <- head(final_genes, 20)
  if(exists("importance_list")) {
    for(fam_name in names(importance_list)) marker_sets[[paste0("2_", fam_name)]] <- head(importance_list[[fam_name]]$Gene, 20)
  }
  
  # 3. 다중 평가지표 추출 함수
  # [FIX-OOF] caret 이 저장한 out-of-fold 예측을 꺼내는 헬퍼.
  #   savePredictions="final" 이면 fit$pred 에 bestTune 조합의 fold 별 예측이 들어 있다.
  #   같은 샘플이 여러 fold 의 hold-out 에 등장하면 확률을 평균한다.
  .get_oof <- function(fit_model) {
    p <- fit_model$pred
    if (is.null(p) || !all(c("Case", "obs", "rowIndex") %in% colnames(p))) return(NULL)
    bt <- fit_model$bestTune
    if (!is.null(bt)) {
      for (nm in names(bt)) if (nm %in% colnames(p)) p <- p[p[[nm]] == bt[[nm]], , drop = FALSE]
    }
    if (nrow(p) == 0) return(NULL)
    agg <- stats::aggregate(p$Case, by = list(rowIndex = p$rowIndex), FUN = mean)
    colnames(agg)[2] <- "prob_Case"
    agg$obs <- p$obs[match(agg$rowIndex, p$rowIndex)]
    agg
  }
  
  # [FIX-OOF + ADD-PRAUC] 재대입 → out-of-fold. PR-AUC 와 AUC 95% CI 를 함께 보고한다.
  #   TRAIN 의 소수 클래스 비율이 낮으면(Normal 29 : Primary 602 ≈ 4.6%)
  #   ROC-AUC 는 구조적으로 낙관적이므로 PR-AUC 병기가 필수다.
  get_comprehensive_metrics <- function(fit_model, data_subset) {
    na_row <- data.frame(Eval="NA", AUC=NA, AUC_CI_low=NA, AUC_CI_high=NA, PR_AUC=NA,
                         Accuracy=NA, F1=NA, Precision=NA, Sensitivity=NA, Specificity=NA)
    if(is.null(fit_model)) return(na_row)
    
    oof <- .get_oof(fit_model)
    if (is.null(oof)) {
      warning("[FIX-OOF] OOF 예측 없음 — in-sample 로 평가됨. trainControl(savePredictions='final') 확인")
      pred_prob <- predict(fit_model, data_subset, type="prob")[,"Case"]
      obs <- data_subset$Group
      eval_type <- "in_sample"
    } else {
      pred_prob <- oof$prob_Case
      obs <- factor(oof$obs, levels = c("Control", "Case"))
      eval_type <- "out_of_fold"
    }
    
    pred_class <- factor(ifelse(pred_prob > 0.5, "Case", "Control"), levels = c("Control", "Case"))
    roc_obj <- pROC::roc(obs, pred_prob, levels = c("Control", "Case"), direction = "<", quiet = TRUE)
    roc_val <- as.numeric(pROC::auc(roc_obj))
    ci_v    <- suppressWarnings(tryCatch(as.numeric(pROC::ci.auc(roc_obj)), error = function(e) c(NA, NA, NA)))
    # [NP-PRAUC] N-P 트랙은 Case(Primary ~602)가 다수 클래스다.
    #   소수 클래스인 Control(Normal 29)을 양성으로 잡아야 PR 곡선이 의미를 갖는다.
    #   확률과 라벨을 함께 뒤집는다. baseline = 0.954 → 0.046.
    pr_val  <- tryCatch(MLmetrics::PRAUC(1 - pred_prob, ifelse(obs == "Control", 1, 0)),
                        error = function(e) NA_real_)
    
    cm <- confusionMatrix(pred_class, obs, positive="Case")
    acc <- as.numeric(cm$overall["Accuracy"]); sens <- as.numeric(cm$byClass["Sensitivity"])
    spec <- as.numeric(cm$byClass["Specificity"]); prec <- as.numeric(cm$byClass["Pos Pred Value"])
    f1 <- as.numeric(cm$byClass["F1"])
    if(is.na(prec)) prec <- 0; if(is.na(f1)) f1 <- 0
    
    return(data.frame(Eval=eval_type, AUC=roc_val, AUC_CI_low=ci_v[1], AUC_CI_high=ci_v[3],
                      PR_AUC=pr_val, Accuracy=acc, F1=f1, Precision=prec,
                      Sensitivity=sens, Specificity=spec))
  }
  
  # 혼동행렬 시각화 전용 함수 (eval_dir로 완전 이관)
  save_confusion_matrix_plot <- function(fit_model, data_subset, model_name, out_dir) {
    if(is.null(fit_model)) return()
    # [FIX-OOF] 재대입 혼동행렬 금지. OOF 가 없을 때만 in-sample 로 후퇴한다.
    oof <- .get_oof(fit_model)
    if (!is.null(oof)) {
      obs <- factor(oof$obs, levels = c("Control", "Case"))
      pred_class <- factor(ifelse(oof$prob_Case > 0.5, "Case", "Control"), levels = c("Control", "Case"))
    } else {
      obs <- data_subset$Group
      pred_class <- predict(fit_model, data_subset)
    }
    cm <- confusionMatrix(pred_class, obs, positive="Case")
    cm_df <- as.data.frame(cm$table)
    p_cm <- ggplot(cm_df, aes(x = Reference, y = Prediction)) +
      geom_tile(aes(fill = Freq), color = "white", linewidth = 1) +
      geom_text(aes(label = Freq), vjust = 0.5, fontface = "bold", size = 8) +
      scale_fill_gradient(low = "#F4FAFE", high = "#E41A1C", name = "Count") + theme_minimal() +
      labs(title = paste("Confusion Matrix:", model_name),
           subtitle = if (!is.null(oof)) "Out-of-fold (patient-level CV)" else "In-sample (OOF unavailable)",
           x = "Actual Class (Reference)", y = "Predicted Class") +
      theme(plot.title = element_text(face = "bold", size = 14, hjust = 0.5), axis.text = element_text(size = 12, face = "bold"), legend.position = "none")
    safe_name <- gsub("[^[:alnum:]]", "_", model_name)
    ggsave(file.path(out_dir, paste0("Confusion_Matrix_", safe_name, ".pdf")), p_cm, width = 6, height = 5)
    ggsave(file.path(out_dir, paste0("Confusion_Matrix_", safe_name, ".jpg")), p_cm, width = 6, height = 5, dpi = 300)
  }
  
  # --- ROC 커브 시각화 전용 함수 (여기를 추가하세요!) ---
  save_roc_curve_plot <- function(fit_model, data_subset, model_name, out_dir) {
    if(is.null(fit_model)) return()
    
    # [FIX-OOF] PPT 에 쓰이는 최종 ROC 를 out-of-fold 로 교체
    oof <- .get_oof(fit_model)
    if (!is.null(oof)) {
      pred_prob <- oof$prob_Case
      obs <- factor(oof$obs, levels = c("Control", "Case"))
      .eval_tag <- "Out-of-fold (patient-level CV)"
    } else {
      pred_prob <- predict(fit_model, data_subset, type="prob")[,"Case"]
      obs <- data_subset$Group
      .eval_tag <- "In-sample (OOF unavailable)"
    }
    roc_obj <- pROC::roc(obs, pred_prob, levels = c("Control", "Case"), direction = "<", quiet = TRUE)
    
    p_roc <- pROC::ggroc(roc_obj, colour = "#E41A1C", size = 1.2) +
      geom_abline(slope = 1, intercept = 1, linetype = "dashed", color = "grey50") +
      theme_bw() +
      labs(title = "Final Integrated Pipeline ROC Curve",
           subtitle = paste0("Model: ", model_name, "  |  ", .eval_tag),
           x = "1 - Specificity (False Positive Rate)", 
           y = "Sensitivity (True Positive Rate)") +
      annotate("text", x = 0.25, y = 0.25, 
               label = sprintf("AUC: %.3f", pROC::auc(roc_obj)), 
               color = "#E41A1C", size = 6, fontface = "bold") +
      theme(plot.title = element_text(face="bold", size=14))
    
    safe_name <- gsub("[^[:alnum:]]", "_", model_name)
    ggsave(file.path(out_dir, paste0("ROC_Curve_", safe_name, ".pdf")), p_roc, width = 6, height = 6)
    ggsave(file.path(out_dir, paste0("ROC_Curve_", safe_name, ".jpg")), p_roc, width = 6, height = 6, dpi = 300)
  }
  
  # 4. 벤치마킹 루프 실행 (🚨 모든 마커 조합에 대해 3대 평가 엔진을 순회 학습하도록 삼중 루프화)
  if(length(marker_sets) > 0) {
    all_bench_results <- data.frame()
    # [FIX-OOF] 1) savePredictions="final" 로 out-of-fold 예측을 확보한다.
    #           2) 토너먼트와 동일한 환자 단위 groupKFold(cv_index)를 주입한다.
    #              무작위 CV 를 쓰면 같은 환자의 샘플이 fold 를 넘나들어 AUC 가 부푼다.
    val_ctrl <- if (exists("cv_index") && is.list(cv_index) && length(cv_index) > 0) {
      trainControl(method = "cv", index = cv_index, classProbs = TRUE,
                   summaryFunction = twoClassSummary, savePredictions = "final")
    } else {
      warning("[FIX-OOF] cv_index 없음 — 무작위 CV 로 대체. 환자 단위 분할이 아님")
      trainControl(method = "cv", number = cv_folds, classProbs = TRUE,
                   summaryFunction = twoClassSummary, savePredictions = "final")
    }
    
    # 3대 평가 엔진 목록 설정
    eval_engines <- list(
      "1_Random_Forest" = list(method = "rf", tuneGrid = NULL),
      "2_GLMNET"        = list(method = "glmnet", tuneGrid = expand.grid(alpha=0.5, lambda=seq(0.001, 0.1, length=5))),
      "3_SVM_Radial"    = list(method = "svmRadial", tuneGrid = NULL)
    )
    
    for(set_name in names(marker_sets)) {
      cur_genes <- head(intersect(make.names(marker_sets[[set_name]]), setdiff(colnames(ml_dat), "Group")), 20)   # [FIX-GK-NAMEMAP 261017f] 원래 심볼 · 안전 이름 모두 ml_dat 열 이름으로 (구: rownames(expr) 비교 → 하이픈 원래 심볼은 아래 ml_dat[, ] 오류 · 안전 이름은 조용히 빠짐)
      if(length(cur_genes) < 2) next
      tmp_dat <- ml_dat[, c(cur_genes, "Group")]
      tmp_dat <- tmp_dat[complete.cases(tmp_dat), ] 
      
      # 각 마커 세트마다 3개의 평가 알고리즘을 전부 학습시킵니다.
      for(engine_name in names(eval_engines)) {
        engine <- eval_engines[[engine_name]]
        
        set.seed(123)
        fit_model <- tryCatch({
          if(is.null(engine$tuneGrid)) {
            train(Group ~ ., data=tmp_dat, method=engine$method, trControl=val_ctrl, metric="ROC")
          } else {
            train(Group ~ ., data=tmp_dat, method=engine$method, trControl=val_ctrl, metric="ROC", tuneGrid=engine$tuneGrid)
          }
        }, error=function(e) NULL)
        
        if(!is.null(fit_model)) {
          metrics <- get_comprehensive_metrics(fit_model, tmp_dat)
          all_bench_results <- rbind(all_bench_results, cbind(
            Marker_Set = set_name, 
            Model = engine_name, 
            metrics
          ))
          save_confusion_matrix_plot(fit_model, tmp_dat, paste(engine_name, set_name), eval_dir)
          save_roc_curve_plot(fit_model, tmp_dat, paste(engine_name, set_name), eval_dir)
        }
      }
    }
  }
  
  # 5. 다중 평가지표 시각화 및 라벨링 정밀화
  if(nrow(all_bench_results) > 0) {
    # X축 라벨을 논문 양식에 맞추어 깔끔하게 정돈합니다.
    all_bench_results$Marker_Set <- gsub("2_Tree_.*", "Tree\n", all_bench_results$Marker_Set)
    all_bench_results$Marker_Set <- gsub("2_Linear_.*", "Linear\n", all_bench_results$Marker_Set)
    all_bench_results$Marker_Set <- gsub("2_Non-linear_.*", "Non-linear\n", all_bench_results$Marker_Set)
    all_bench_results$Marker_Set <- gsub("1_1st_ML_Ensemble", "Final\nEnsemble", all_bench_results$Marker_Set)
    all_bench_results$Marker_Set <- gsub("0_2nd_ML_BPWV_Final", "2nd tier\ntop 20", all_bench_results$Marker_Set)   # [FIX-EMOJI 261017g] PDF 장치가 이모지를 못 그림
    
    write_xlsx(list(Multi_Metric_Results = all_bench_results), file.path(eval_dir, "2_Benchmarking_Multi_Metric_Results.xlsx"))
    
    # fill 인자에 'Model'을 할당하여 3색 대비 박스가 컬럼별로 이쁘게 도지(Dodge)되도록 설정합니다.
    p_box <- ggplot(all_bench_results, aes(x=Marker_Set, y=as.numeric(AUC), colour=Model)) +   # [BENCH-PLOT 261031r] 칸마다 값 1개 → 상자 대신 평가 엔진별 색 점 + 값
      geom_point(position=position_dodge(0.7), size=3.2) +
      geom_text(aes(label=sprintf("%.3f", as.numeric(AUC))), position=position_dodge(0.7), vjust=-0.9, size=2.7, show.legend=FALSE) +
      scale_colour_brewer(palette = "Set1") +
      scale_y_continuous(expand = expansion(mult = c(0.05, 0.12))) +
      theme_bw() + 
      labs(title="Clinical Benchmarking: Native Family vs 1st & 2nd ML", 
           subtitle="One CV AUC per marker set x evaluator (patient-level folds; markers chosen on full TRAIN, not independent)",
           x="Marker Combination Source", 
           y="AUC Score") +
      theme(axis.text.x = element_text(face="bold", size=10), 
            legend.position="bottom", 
            legend.title=element_blank())
    
    save_triple_combo(p_box, eval_dir, "2_All_Combinations_AUC_Boxplot", width=10, height=7)
  }
  try({ stopCluster(cl); registerDoSEQ() }, silent=TRUE)
  
  # =========================================================================
  # [PART 4.5] STRICT NESTED LOCO (1st ML vs 2nd ML Dual Audit)
  # =========================================================================
  message("\n=========================================================================")
  message("### [PART 4.5] Data Leakage Audit: 1st ML vs 2nd ML LOCO ###")
  message("=========================================================================")
  
  tryCatch({
    library(limma); library(survival)
    loco_out_dir <- eval_dir
    
    if(!"Sample" %in% colnames(meta)) {
      if("Sample_ID" %in% colnames(meta)) meta <- meta %>% dplyr::rename(Sample=Sample_ID) else meta <- meta %>% rownames_to_column("Sample")
    }
    meta$Sample <- gsub("\\.", "-", meta$Sample); colnames(expr) <- gsub("\\.", "-", colnames(expr))
    
    label_map <- data.frame(Sample = rownames(ml_dat_raw), ML_Label = as.character(ml_dat_raw$Group), stringsAsFactors = FALSE) %>% left_join(meta %>% dplyr::select(Sample, Group), by = "Sample")
    control_group_loco <- unique(label_map$Group[label_map$ML_Label == "Control"])[1]
    case_group_loco    <- unique(label_map$Group[label_map$ML_Label == "Case"])[1]
    loco_groups <- c(control_group_loco, case_group_loco)
    
    if(!"Cohort" %in% colnames(meta)) meta <- meta %>% mutate(Cohort = case_when(grepl("TCGA", Batch, ignore.case=T) ~ "TCGA", grepl("CGGA", Batch, ignore.case=T) ~ "CGGA", grepl("GEO", Batch, ignore.case=T) ~ "GEO", TRUE ~ "Other"))
    if ("Cohort_ID" %in% colnames(meta)) meta$Cohort <- as.character(meta$Cohort_ID)   # [LOCO-COH 261031r] 구: Batch 정규식 → CPTAC-3 · GSE301596 이 Other 로 빠지고 CGGA 3개가 하나로
    
    # [LOCO-ALIGN 261031r] 주 분석 TRAIN 행렬(원발 기준 정렬)을 쓴다. 정렬은 코호트마다 그 코호트의 기준 원발만 써서
    #   코호트 사이에 정보가 오가지 않는다 (유전자별 공통 상수만 공유 — 모든 코호트에 같은 1차 변환).
    #   구: ComBat(mod = ~Group)이 좌출 코호트까지 함께 적합해 기준선이 오염돼 raw 행렬을 썼다 (pre_ComBat_raw).
    #   단, 새 코호트에 적용하려면 그 코호트의 기준 원발이 있어야 한다 — 외부 잠금 검증은 코호트 안 z 로 따로 본다.
    .loco_expr <- expr
    .loco_source <- "aligned_anchor"
    message("   [LOCO] 원발 기준 정렬 TRAIN 행렬 · 코호트 = Cohort_ID")
    
    target_meta <- meta %>% filter(Group %in% loco_groups, Cohort != "Other")
    target_samples <- intersect(target_meta$Sample, colnames(.loco_expr))
    target_meta <- target_meta %>% filter(Sample %in% target_samples)
    cohorts <- unique(target_meta$Cohort)
    
    genes_1st_ml <- if(exists("final_genes")) final_genes else c()
    genes_2nd_ml <- if(exists("final_master_ranking")) head(final_master_ranking$Gene, 20) else c()
    
    if(length(cohorts) >= 2) {
      loco_results <- data.frame(); pb_loco <- txtProgressBar(min = 0, max = length(cohorts), style = 3); idx_loco <- 1
      
      for(test_cohort in cohorts) {
        train_meta <- target_meta %>% filter(Cohort != test_cohort); test_meta  <- target_meta %>% filter(Cohort == test_cohort)
        train_expr <- .loco_expr[, train_meta$Sample, drop=FALSE]; test_expr  <- .loco_expr[, test_meta$Sample, drop=FALSE]
        
        if(length(unique(train_meta$Group))<2 || length(unique(test_meta$Group))<2) { setTxtProgressBar(pb_loco, idx_loco); idx_loco <- idx_loco + 1; next }
        group_factor <- factor(train_meta$Group, levels=c(control_group_loco, case_group_loco))
        
        # [1] Nested Model (원형 log2 스케일 정합에 따른 1.0 임계치 동기화) [1]
        design <- model.matrix(~ group_factor); fit <- lmFit(train_expr, design); fit <- eBayes(fit)
        tt <- topTable(fit, coef=2, number=Inf, sort.by="none")
        nested_degs <- rownames(tt)[tt$adj.P.Val < 0.05 & abs(tt$logFC) > 1.0]
        if(length(nested_degs) < 10) nested_degs <- rownames(tt)[order(tt$P.Value)][1:100]
        # [FIX-LOCO-SYMBOL] make.names 는 "HLA-A" → "HLA.A" 로 바꾸는데 train_expr 의
        #   rownames 는 원본 심볼이다. 그대로 인덱싱하면 subscript out of bounds.
        #   행렬 인덱싱은 원본 심볼로, data.frame 컬럼명만 make.names 로 쓴다.
        raw_nested_genes  <- nested_degs[1:min(20, length(nested_degs))]
        raw_nested_genes  <- intersect(raw_nested_genes, intersect(rownames(train_expr), rownames(test_expr)))
        safe_nested_genes <- make.names(raw_nested_genes)
        if (length(raw_nested_genes) < 2) { setTxtProgressBar(pb_loco, idx_loco); idx_loco <- idx_loco + 1; next }
        
        test_dat <- t(test_expr) %>% as.data.frame(); colnames(test_dat) <- make.names(colnames(test_dat)); test_dat$Group <- factor(test_meta$Group, levels=c(control_group_loco, case_group_loco))
        
        nested_train <- t(train_expr[raw_nested_genes, , drop=FALSE]) %>% as.data.frame(); colnames(nested_train) <- safe_nested_genes; nested_train$Group <- group_factor
        .loco_const <- function(d) all(vapply(d[, setdiff(names(d), "Group"), drop = FALSE], function(v) length(unique(v)) <= 1, logical(1)))   # [FIX-LOCO-CONST]
        if (.loco_const(nested_train)) {   # [FIX-LOCO-CONST] 입력이 전부 상수면 randomForest 가 끝나지 않는다 (뿌리 노드만 남으면 무한 재시도)
          message(sprintf("   ⚠️ [LOCO] %s: nested 입력 %d개가 학습 표본에서 전부 상수 — RF 생략 (AUC NA)", test_cohort, ncol(nested_train) - 1L)); auc_nested <- NA_real_
        } else {
          set.seed(123); fit_nested <- train(Group ~ ., data = nested_train, method = "rf", trControl = trainControl(method = "none", classProbs = TRUE), tuneGrid = data.frame(mtry = max(1L, floor(sqrt(length(safe_nested_genes))))))
          auc_nested <- as.numeric(pROC::auc(pROC::roc(test_dat$Group, predict(fit_nested, test_dat[, c(intersect(safe_nested_genes, colnames(test_dat)), "Group"), drop = FALSE], type = "prob")[, case_group_loco], quiet = TRUE)))
        }
        
        # [2] 1st ML Leaky Evaluation
        # [FIX-LOCO-SYMBOL] make.names 된 이름을 원본 rownames 와 intersect 하면
        #   하이픈 유전자가 조용히 사라진다. 원본 심볼로 교집합을 잡는다.
        leaky_1st <- intersect(as.character(genes_1st_ml), intersect(rownames(train_expr), rownames(test_expr)))
        auc_leaky_1st <- NA_real_
        if (length(leaky_1st) >= 2) {
          leaky_train_1st <- t(train_expr[leaky_1st, , drop = FALSE]) %>% as.data.frame(); colnames(leaky_train_1st) <- make.names(leaky_1st); leaky_train_1st$Group <- group_factor
          if (.loco_const(leaky_train_1st)) {   # [FIX-LOCO-CONST]
            message(sprintf("   ⚠️ [LOCO] %s: 1차 고정 마커 %d개가 학습 표본에서 전부 상수 — RF 생략 (AUC NA)", test_cohort, length(leaky_1st)))
          } else {
            set.seed(123); fit_leaky_1st <- train(Group ~ ., data = leaky_train_1st, method = "rf", trControl = trainControl(method = "none", classProbs = TRUE), tuneGrid = data.frame(mtry = max(1L, floor(sqrt(length(leaky_1st))))))
            auc_leaky_1st <- as.numeric(pROC::auc(pROC::roc(test_dat$Group, predict(fit_leaky_1st, test_dat[, c(make.names(leaky_1st), "Group"), drop = FALSE], type = "prob")[, case_group_loco], quiet = TRUE)))
          }
        }
        
        # [3] 2차 — 티어 리스트 상위 20 · 동일 가중 sign(logFC) 점수 (좌출 코호트 안에서 유전자별 z-score) [A-4.5 · 2ND-TIER 261026q]
        #   구: 상위 20 RF = 최종 후보 전체(≤ 20)라 1차와 같은 유전자 집합이었고 1차 결과를 되풀이했다.
        #   유전자 목록은 전체 TRAIN 에서 정해졌으므로 1차 고정 마커와 같은 '누수 포함' 조건이다. (구 '하이브리드 vs 동일 가중' 비교는 가중치가 없어 삭제)
        auc_bpwv_loco <- NA_real_
        .bpl <- if (exists(".bpwv_pair")) .bpwv_pair(20) else NULL
        if (!is.null(.bpl)) .bpl <- .bpl[.bpl$Gene %in% rownames(test_expr), , drop = FALSE]
        if (!is.null(.bpl) && nrow(.bpl) >= 2) {
          .zt <- t(scale(t(test_expr[.bpl$Gene, , drop = FALSE]))); .zt[!is.finite(.zt)] <- 0
          .yl <- factor(test_meta$Group, levels = c(control_group_loco, case_group_loco))
          .aucl <- function(s) tryCatch(as.numeric(pROC::auc(pROC::roc(.yl, s, levels = c(control_group_loco, case_group_loco),
                                                                        direction = "<", quiet = TRUE))), error = function(e) NA_real_)
          auc_bpwv_loco <- .aucl(as.numeric(crossprod(.zt, .bpl$W_Class)))
        }

        loco_results <- rbind(loco_results, data.frame(Left_Out_Cohort = test_cohort, AUC_Nested = auc_nested, AUC_1st_ML = auc_leaky_1st, Inflation_1st = auc_leaky_1st - auc_nested, AUC_2nd_Tier = auc_bpwv_loco))
        setTxtProgressBar(pb_loco, idx_loco); idx_loco <- idx_loco + 1
      }
      close(pb_loco)
      if(nrow(loco_results) > 0) {
        loco_results$Matrix_Source <- .loco_source   # [FIX-LOCO-COMBAT] 감사 추적용
        write_xlsx(list(LOCO = loco_results,
                        Meta = data.frame(Item = c("Matrix_Source", "N_Cohorts", "Cohort_Definition"),
                                          Value = c(.loco_source, length(cohorts),
                                                    "Cohort_ID (TRAIN 분석 코호트 · 두 군을 모두 가진 코호트만 시험) · 행렬 = 원발 기준 정렬 TRAIN (좌출 코호트도 자기 기준 원발로만 정렬) — LOCO-COH 261031r"))),
                   file.path(loco_out_dir, "4.5_Nested_LOCO_Dual_Leakage_Assessment.xlsx"))
      }
    }
    # [PLOT-LOCO] 코호트별 3모델 AUC + Inflation 라벨
    #   Inflation = (마커 고정 모델 AUC) - (fold 내부에서 재선택한 nested AUC)
    #   0 근처 = 누수 없음 / 양수가 클수록 마커 선택 단계의 누수가 크다는 뜻
    if (exists("loco_results") && is.data.frame(loco_results) && nrow(loco_results) > 0) {
      loco_long <- loco_results %>%
        dplyr::select(Left_Out_Cohort, AUC_Nested, AUC_1st_ML, AUC_2nd_Tier) %>%
        tidyr::pivot_longer(cols = c(AUC_Nested, AUC_1st_ML, AUC_2nd_Tier),
                            names_to = "Model", values_to = "AUC") %>%
        dplyr::mutate(Model = factor(Model,
                                     levels = c("AUC_Nested", "AUC_1st_ML", "AUC_2nd_Tier"),
                                     labels = c("Nested (re-selected in fold)", "1st ML (fixed markers)",
                                                "2nd tier top-20 (equal weights, fixed genes)")))

      infl_lab <- loco_results %>%
        dplyr::transmute(Left_Out_Cohort,
                         lab = sprintf("Inflation 1st %+.3f", Inflation_1st))

      p_loco <- ggplot(loco_long, aes(x = Left_Out_Cohort, y = AUC, fill = Model)) +
        geom_col(position = position_dodge(0.8), width = 0.7, colour = "black", na.rm = TRUE) +
        geom_hline(yintercept = 0.5, linetype = "dashed", colour = "grey40") +
        geom_text(aes(label = ifelse(is.na(AUC), "", sprintf("%.3f", AUC))),
                  position = position_dodge(0.8), vjust = -0.4, size = 3, na.rm = TRUE) +
        geom_text(data = infl_lab, inherit.aes = FALSE,
                  aes(x = Left_Out_Cohort, y = 1.10, label = lab),
                  size = 3, fontface = "bold", colour = "grey20") +
        scale_fill_manual(values = c("#999999", "#4981BF", "#E41A1C")) +
        coord_cartesian(ylim = c(0, 1.16)) +
        labs(title = "Leave-One-Cohort-Out Leakage Audit",
             subtitle = sprintf("Matrix source: %s  |  Inflation = fixed-marker AUC - nested AUC",
                                if (exists(".loco_source")) .loco_source else "unknown"),
             x = "Left-out cohort", y = "AUC on left-out cohort") +
        theme_bw() +
        theme(legend.position = "bottom", legend.title = element_blank(),
              axis.text.x = element_text(face = "bold"))
      
      save_triple_combo(p_loco, loco_out_dir, "4.5_LOCO_Inflation_Plot", width = 9, height = 6)
      message("   ✅ [PLOT-LOCO] 4.5_LOCO_Inflation_Plot 저장 완료")
    }
  }, error = function(e) warning("🚨 Nested LOCO Error: ", e$message))
  
  
  # ==============================================================================
  # [PART 4.6] Strict Classifier-Level Permutation Test (1st vs 2nd ML)
  # ==============================================================================
  message("\n-> [PART 4.6] Running Permutation Test for 1st ML & 2nd ML (Parallel Mode)...")
  
  tryCatch({
    suppressMessages({ library(doParallel); library(foreach); library(randomForest); library(pROC); library(doRNG) })
    n_perm <- if (exists("N_PERM")) N_PERM else 1000L
    
    target_sets <- list()
    if(exists("final_genes")) target_sets[["1_1st_ML_Ensemble"]] <- intersect(make.names(final_genes), colnames(ml_dat))
    # [A-4.6 · 2ND-TIER 261026q] 2차는 RF 라벨 순열을 하지 않는다 (1차와 같은 유전자 집합) — 2차 검정은 PART 4.8 nested CV
    
    perm_summary_list <- list()
    cl_perm <- makePSOCKcluster(detectCores() - 1); registerDoParallel(cl_perm)
    
    for(set_name in names(target_sets)) {
      safe_genes <- target_sets[[set_name]]
      if(length(safe_genes) < 2) next
      target_data <- ml_dat[, c(safe_genes, "Group")]
      target_data <- target_data[complete.cases(target_data), ] 
      
      mtry_val <- max(1L, floor(sqrt(length(safe_genes))))
      # [FIX-PERM] 관측/귀무 모델의 ntree 를 일치시킨다.
      #   기존: 관측 200 · 순열 500 → 서로 다른 절차의 분포를 비교하고 있었음.
      PERM_NTREE <- 500L
      set.seed(123); fit_real <- randomForest(Group ~ ., data = target_data, ntree = PERM_NTREE, mtry = mtry_val)
      real_auc <- as.numeric(auc(roc(response = target_data$Group, predictor = fit_real$votes[, 2], quiet = TRUE)))
      
      set.seed(42)
      perm_aucs <- foreach(p = seq_len(n_perm), .combine = c, .packages = c("randomForest", "pROC")) %dorng% {
        perm_d <- target_data; perm_d$Group <- sample(perm_d$Group)
        fit_p <- randomForest(Group ~ ., data = perm_d, ntree = PERM_NTREE, mtry = mtry_val)
        return(as.numeric(auc(roc(response = perm_d$Group, predictor = fit_p$votes[, 2], quiet = TRUE))))
      }
      
      p_val_perm <- (sum(perm_aucs >= real_auc) + 1L) / (n_perm + 1L)
      p_val_str  <- if (p_val_perm <= 1/(n_perm + 1)) sprintf("< %.4f", 1/(n_perm + 1)) else sprintf("%.4f", p_val_perm)
      
      p_dist <- ggplot(data.frame(AUC = perm_aucs), aes(x = AUC)) +
        geom_histogram(bins = 30, fill = ifelse(grepl("2nd", set_name), "steelblue", "gray80"), color = "black") +
        geom_vline(xintercept = real_auc, color = "red", linetype = "dashed", linewidth = 1.2) +
        annotate("text", x = real_auc, y = Inf, label = sprintf("Real AUC = %.3f\nP = %s", real_auc, p_val_str), color = "red", hjust = if (real_auc > 0.7) 1.08 else -0.08, vjust = 1.5) +   # [PERM-LABEL 261031r] 오른쪽 끝에서 잘리던 글자
        xlim(0, 1) + labs(title = sprintf("Permutation Test: %s", set_name), subtitle = sprintf("N=%d label shuffles", n_perm), x = "Permuted AUC", y = "Frequency") + theme_bw()
      save_triple_combo(p_dist, eval_dir, paste0("4.6_Permutation_Null_Dist_", set_name), width = 6, height = 4)
      
      perm_summary_list[[set_name]] <- data.frame(Model_Stage = set_name, Real_AUC = round(real_auc, 4), Permuted_Mean_AUC = round(mean(perm_aucs), 4), P_value = p_val_str)
    }
    
    stopCluster(cl_perm); registerDoSEQ()
    if(length(perm_summary_list) > 0) write_xlsx(do.call(rbind, perm_summary_list), file.path(eval_dir, "4.6_Permutation_Test_Dual_Summary.xlsx"))
    # [2ND-TIER 261026q] 구 HYB-4.6(궤적 축 순열검정 · 생존 축 고정)은 2차에 가중치가 없어 삭제 — 2차 검정은 PART 4.8 · 궤적–예후 연관 순열은 S9t
    
  }, error = function(e) { stopCluster(cl_perm); registerDoSEQ(); warning("🚨 Permutation Test Error: ", e$message) })
  
  # ==============================================================================
  # [PART 4.7] Strict Universal Ablation Analysis (Dual-Evaluator)
  # ==============================================================================
  message("\n-> [PART 4.7] Running Strict Universal Ablation Analysis (Dual-Evaluator)...")
  
  tryCatch({
    out_dir <- eval_dir # 출력 경로 고정
    trk_str <- if (exists("TRACK")) TRACK else if (exists("COHORT_PLAN") && length(COHORT_PLAN$track)) paste(COHORT_PLAN$cancer, COHORT_PLAN$track) else if (exists("PAN_CANCER")) paste(PAN_CANCER$CANCER_TYPE, PAN_CANCER$ANALYSIS_TRACK) else "Unknown_Track"   # [TRK-LABEL 261031r] 구: 언제나 Unknown_Track
    cv_num  <- if(exists("cv_folds")) cv_folds else 5L
    
    # 1. 4단계 엄격한 마커 세트 구성 (파이프라인 흐름 그대로)
    S1_Base_DEG <- if(exists("deg_res") && "Gene" %in% colnames(deg_res)) {
      head(deg_res$Gene[order(deg_res$adj.P.Val)], 20)
    } else { head(colnames(ml_dat)[-ncol(ml_dat)], 20) }
    
    safe_raw_genes <- if(exists("raw_final_genes")) raw_final_genes[!is.na(raw_final_genes)] else S1_Base_DEG
    S2_1st_ML_Ensemble <- head(safe_raw_genes, 20)
    
    valid_filter_genes <- if(exists("final_genes")) final_genes else if(exists("clean_genes_df")) clean_genes_df$Gene else safe_raw_genes
    S3_Gatekeeper <- head(intersect(safe_raw_genes, valid_filter_genes), 20)
    
    S4_2nd_ML_BPWV <- if(exists("final_master_ranking") && !is.null(final_master_ranking)) {
      head(final_master_ranking$Gene, 20)
    } else { S3_Gatekeeper }
    
    ablation_list <- list(
      "S1_Base_DEG"        = S1_Base_DEG,
      "S2_1st_ML_Ensemble" = S2_1st_ML_Ensemble,
      "S3_Gatekeeper"      = S3_Gatekeeper,
      "S4_2nd_Tier_Top20"  = S4_2nd_ML_BPWV
    )
    
    # 2. 5-Fold CV 설정 (두 평가자 공통 사용)
    # [FIX-ABLATION] 토너먼트와 동일한 환자 단위 groupKFold 를 사용한다.
    #   무작위 CV 는 같은 환자의 샘플을 fold 사이에 쪼개 AUC 를 부풀린다.
    fit_control <- if (exists("cv_index") && is.list(cv_index) && length(cv_index) > 0) {
      caret::trainControl(method = "cv", index = cv_index, classProbs = TRUE,
                          summaryFunction = caret::twoClassSummary,
                          savePredictions = "final", verboseIter = FALSE)
    } else {
      warning("[FIX-ABLATION] cv_index 없음 — 무작위 CV 로 대체")
      caret::trainControl(method = "cv", number = cv_num, classProbs = TRUE,
                          summaryFunction = caret::twoClassSummary,
                          savePredictions = "final", verboseIter = FALSE)
    }
    ablation_res <- list()
    pb_abl <- txtProgressBar(min = 0, max = length(ablation_list), style = 3); idx <- 1
    
    for(scen in names(ablation_list)) {
      features <- intersect(make.names(ablation_list[[scen]]), colnames(ml_dat))   # [FIX-GK-NAMEMAP 261017f] 원래 심볼 → ml_dat 열 이름 (구: 하이픈 유전자가 조용히 빠짐)
      if(length(features) < 2) { setTxtProgressBar(pb_abl, idx); idx <- idx + 1; next }
      
      scen_dat <- ml_dat[, c(features, "Group")]
      scen_dat <- scen_dat[complete.cases(scen_dat), ]
      
      # [FIX-ABLATION] max(results$ROC) 는 튜닝 그리드 전체의 최댓값 → winner's curse.
      #   선택된 bestTune 의 CV AUC 를 쓴다.
      .best_roc <- function(fit) {
        if (is.null(fit) || is.null(fit$results) || is.null(fit$bestTune)) return(NA_real_)
        r <- fit$results
        for (nm in names(fit$bestTune)) if (nm %in% colnames(r)) r <- r[r[[nm]] == fit$bestTune[[nm]], , drop = FALSE]
        if (nrow(r) == 0 || !"ROC" %in% colnames(r)) return(NA_real_)
        as.numeric(r$ROC[1])
      }
      # [ADD-PRAUC] OOF 예측으로 PR-AUC 를 함께 산출 (소수 클래스 비율이 낮을 때 필수)
      .oof_prauc <- function(fit) {
        p <- fit$pred
        if (is.null(p) || !all(c("Case","obs","rowIndex") %in% colnames(p))) return(NA_real_)
        bt <- fit$bestTune
        if (!is.null(bt)) for (nm in names(bt)) if (nm %in% colnames(p)) p <- p[p[[nm]] == bt[[nm]], , drop = FALSE]
        if (nrow(p) == 0) return(NA_real_)
        a <- stats::aggregate(p$Case, by = list(rowIndex = p$rowIndex), FUN = mean)
        o <- p$obs[match(a$rowIndex, p$rowIndex)]
        tryCatch(MLmetrics::PRAUC(a$x, ifelse(o == "Case", 1, 0)), error = function(e) NA_real_)
      }
      
      # [Evaluator 1] Random Forest (분류력 한계 테스트)
      set.seed(123)
      fit_rf <- suppressWarnings(caret::train(Group ~ ., data = scen_dat, method = "rf", trControl = fit_control, metric = "ROC", tuneLength = 3))
      auc_rf <- .best_roc(fit_rf);  pr_rf <- .oof_prauc(fit_rf)
      
      # [Evaluator 2] GLMNET (선형 규제 안정성 테스트)
      set.seed(123)
      fit_glm <- suppressWarnings(caret::train(Group ~ ., data = scen_dat, method = "glmnet", trControl = fit_control, metric = "ROC", tuneGrid = expand.grid(alpha=0.5, lambda=seq(0.001, 0.1, length=5))))
      auc_glm <- .best_roc(fit_glm); pr_glm <- .oof_prauc(fit_glm)
      
      ablation_res[[scen]] <- data.frame(Scenario = scen, Feature_Count = length(features),
                                         RF_AUC = auc_rf, RF_PRAUC = pr_rf,
                                         GLMNET_AUC = auc_glm, GLMNET_PRAUC = pr_glm,
                                         stringsAsFactors = FALSE)
      setTxtProgressBar(pb_abl, idx); idx <- idx + 1
    }
    close(pb_abl)
    
    # 3. 결과 저장 및 시각화
    df_abl <- do.call(rbind, ablation_res); rownames(df_abl) <- NULL
    write_xlsx(df_abl, file.path(out_dir, "4.7_Ablation_Analysis_Summary.xlsx"))
    
    df_abl_long <- df_abl %>% pivot_longer(cols = c(RF_AUC, GLMNET_AUC), names_to = "Evaluator", values_to = "AUC") %>% mutate(Scenario = factor(Scenario, levels = names(ablation_list)))
    p_abl <- ggplot(df_abl_long, aes(x = Scenario, y = AUC, fill = Evaluator)) +
      geom_bar(stat = "identity", position = position_dodge(0.7), width = 0.6, color = "black") +
      geom_text(aes(label = sprintf("%.3f", AUC)), position = position_dodge(0.7), vjust = -0.8, fontface = "bold", size=3.5) +
      coord_cartesian(ylim = c(0.4, 1.05)) + scale_fill_manual(values = c("RF_AUC" = "#999999", "GLMNET_AUC" = "#E41A1C")) +
      labs(title = sprintf("[%s] Pipeline Component Ablation Analysis", trk_str), subtitle = "Dual-evaluator CV AUC across selection stages (patient-level grouped CV; not an independent test)", x = "Pipeline Stage", y = "Cross-Validated AUC") + 
      theme_bw() + theme(axis.text.x = element_text(angle = 15, hjust = 1, face = "bold"), legend.position = "bottom")
    save_triple_combo(p_abl, out_dir, "4.7_Ablation_Analysis_Plot", width = 9, height = 6)
    message("\n ✅ [Success] Dual-Evaluator Ablation Analysis Completed.")
    
  }, error = function(e) warning("🚨 Ablation Analysis Error: ", e$message))
  
  
  # ==============================================================================
  # [PART 4.8 · 2ND-TIER 261026q] 2차 선정 규칙 — 환자 수준 nested CV (5-fold × 10 반복, 사건 층화, 환자 묶음)
  #   구 A5(부트스트랩 가중치 Jaccard) · 4.6-HYB(궤적 축 순열) · 4.9(가중 방식 비교)를 대체한다 — 2차에 가중치가 없다.
  #   폴드마다 학습 환자만으로: Cox → Gatekeeper 재판정(같은 규칙) → 후보 → 같은 후보 집합에서 규칙 4개
  #     Final  = 티어 리스트(S → R → C) 상위 20 — R 티어도 학습 환자 안의 상보쌍 반표본 100쌍으로 다시 판정
  #     Surv   = 생존 근거(학습 폴드 Cox p) 상위 20        RF = 1차 RF 순 상위 20
  #     Random = 후보에서 무작위 20 — 100회 (표준 대조군 · 무작위 시그니처 기준선, Venet 2011)
  #   시험: 시험 환자 첫 표본 · 학습 폴드 평균/SD 로 z · 동일 가중 · 방향 = sign(학습 폴드 β) → 반복마다 OOF C-index
  #   ΔC 95% CI = 반복별 환자 부트스트랩 1000회를 합친 분위수 · 무작위 대비 = 무작위 100개 중 그 규칙 이상인 비율 (반복 평균)
  #   폴드 분할 · Surv · RF · 무작위 첫 회 계산은 14-BPWV-R_v2_eval_261026.R 과 같다 → Surv · RF 의 C 는 그 결과의 R3 · R5 와 같아야 한다
  #   후보가 20개 이하인 폴드에서는 규칙들이 같은 집합을 고른다 (Fold_Detail · Rules_Identical 로 표시)
  # ==============================================================================
  message("\n-> [PART 4.8] 2nd-tier selection rules — patient-level nested CV (5 x 10, Final / Survival / RF / Random)...")

  tryCatch({
    if (!exists("T2") || !exists("T2_EX") || !exists(".t2_tier") || !exists("T2_RAWG"))
      stop("2차 티어 블록 산출물(T2 · T2_EX)이 없음 — PART 2.5 가 실행되지 않았다")
    .n8_t0 <- Sys.time()
    .n8_folds <- function(r) {                           # v2 평가 .make_folds 와 같은 시드 · 같은 층화
      set.seed(T2$SEED + r)
      fold <- integer(length(T2_PT))
      for (e in sort(unique(T2_PTEV))) { i <- which(T2_PTEV == e); i <- i[sample.int(length(i))]; fold[i] <- rep_len(seq_len(T2$N_FOLD), length(i)) }
      fold
    }
    T2_FOLDS <- lapply(seq_len(T2$N_REPEAT), .n8_folds)
    .n8_tasks <- unlist(lapply(seq_len(T2$N_REPEAT), function(r) lapply(seq_len(T2$N_FOLD), function(k) list(r = r, k = k))), recursive = FALSE)
    .n8_fold_task <- function(tk) {
      t0 <- Sys.time()
      fold <- T2_FOLDS[[tk$r]]
      trp <- which(fold != tk$k); tep <- which(fold == tk$k)
      itr <- unlist(T2_IDX[trp], use.names = FALSE); ite <- T2_PT1[tep]
      sb  <- 1000L * tk$r + 10L * tk$k
      Etr <- T2_EX[T2_RAWG, itr, drop = FALSE]
      cx  <- .t2_cox_many(Etr, T2_TM[itr], T2_ST[itr])
      mu  <- rowMeans(Etr); sdg <- apply(Etr, 1, stats::sd)
      gk  <- .t2_gatekeeper(cx, T2_RAWG)
      cand <- gk$final; n <- min(T2$TOP_N, length(cand))
      ## R 티어 — 학습 환자 안에서 상보쌍 반표본 (후보 고정 · Cox 만 재적합)
      ptev <- T2_PTEV[trp]; idx <- T2_IDX[trp]
      HP <- lapply(seq_len(T2$N_PAIR), function(h) {
        a <- .t2_split(h, ptev, T2$SEED + 1000000L + 100L * sb)
        f <- function(sel) { ii <- unlist(idx[sel], use.names = FALSE)
          cxh <- .t2_cox_many(T2_EX[cand, ii, drop = FALSE], T2_TM[ii], T2_ST[ii]); list(p = cxh[, "p"], b = cxh[, "beta"]) }
        list(A = f(a), B = f(!a))
      })
      .m <- function(part, field) matrix(vapply(HP, function(x) unname(x[[part]][[field]]), numeric(length(cand))), nrow = length(cand))
      P  <- cbind(.m("A", "p"), .m("B", "p")); Bm <- cbind(.m("A", "b"), .m("B", "b"))
      K  <- as.integer(max(1L, min(T2$TOP_N, floor(length(cand) / 2))))
      SA <- .t2_selagr(P, Bm, unname(cx[cand, "beta"]), K)
      tab <- .t2_tier(cand, gk$df, SA$SEL, SA$AGR)
      dfm <- gk$df[match(cand, gk$df$Gene), , drop = FALSE]
      pv  <- stats::setNames(dfm$P_Value, cand); lf <- stats::setNames(dfm$logFC, cand)
      rules <- list(Final = head(tab$Gene, n), Surv = head(cand[order(pv[cand], -abs(lf[cand]))], n), RF = head(cand, n))
      rnd <- lapply(seq_len(T2$N_RAND), function(j) {
        set.seed(T2$SEED + 200000L + sb + (j - 1L) * 7919L)     # j = 1 은 v2 평가 R6 과 같은 시드
        if (length(cand) > n) sample(cand, n) else cand })
      Zc  <- t((T2_EX[cand, ite, drop = FALSE] - mu[cand]) / ifelse(sdg[cand] > 0, sdg[cand], 1)); Zc[!is.finite(Zc)] <- 0
      dirc <- stats::setNames(.t2_sgn(cx[cand, "beta"]), cand)
      sc  <- function(g) if (length(g)) as.numeric(Zc[, g, drop = FALSE] %*% dirc[g]) else rep(NA_real_, length(ite))
      SR  <- matrix(vapply(rules, sc, numeric(length(ite))), nrow = length(ite), dimnames = list(NULL, names(rules)))
      SX  <- matrix(vapply(rnd, sc, numeric(length(ite))), nrow = length(ite))
      nt  <- table(factor(tab$Tier, levels = c("S", "R", "C")))
      list(scores = data.frame(r = tk$r, k = tk$k, PID = T2_PT[tep], tm = T2_TM[ite], st = T2_ST[ite], SR, stringsAsFactors = FALSE),
           rand = SX,
           detail = data.frame(Repeat = tk$r, Fold = tk$k, N_Train_Samples = length(itr), N_Test_Patients = length(ite),
                               Events_Train = sum(T2_ST[itr] == 1), Events_Test = sum(T2_ST[ite] == 1),
                               Gate_Mode = gk$mode, N_Cand = length(cand), K = K, N_S = as.integer(nt["S"]), N_R = as.integer(nt["R"]),
                               N_C = as.integer(nt["C"]), Overlap_Final_Surv = length(intersect(rules$Final, rules$Surv)),
                               Overlap_Final_RF = length(intersect(rules$Final, rules$RF)),
                               Rules_Identical = length(cand) <= T2$TOP_N,
                               Seconds = round(as.numeric(difftime(Sys.time(), t0, units = "secs")), 1), stringsAsFactors = FALSE))
    }
    .n8_ncore <- max(1L, min(length(.n8_tasks), parallel::detectCores(logical = TRUE) - 1L), na.rm = TRUE)
    message(sprintf("   [4.8] %d 반복 × %d 폴드 = %d 작업 · 폴드마다 반표본 %d쌍 · 무작위 %d회 · 코어 %d",
                    T2$N_REPEAT, T2$N_FOLD, length(.n8_tasks), T2$N_PAIR, T2$N_RAND, .n8_ncore))
    .n8_cl <- NULL
    if (.n8_ncore > 1)
      .n8_cl <- tryCatch(.t2_mkcl(.n8_ncore, c("T2", "T2_EX", "T2_TM", "T2_ST", "T2_IDX", "T2_PT", "T2_PT1", "T2_PTEV", "T2_RAWG",
                                               "T2_FOLDS", "T2_COX_ENGINE", ".t2_lfc_map", ".t2_lfc", ".t2_sgn", ".t2_cox1", ".t2_cox_many",
                                               ".t2_gatekeeper", ".t2_split", ".t2_selagr", ".t2_tier", ".t2_cidx", ".n8_fold_task"),
                                  environment()),
                         error = function(e) { message("   ⚠️ [4.8] 병렬 클러스터 생성 실패 → 직렬 실행: ", conditionMessage(e)); NULL })
    .n8_res <- tryCatch(if (is.null(.n8_cl)) lapply(.n8_tasks, .n8_fold_task) else
                          parallel::parLapplyLB(.n8_cl, .n8_tasks, function(tk) tryCatch(.n8_fold_task(tk), error = function(e) list(error = conditionMessage(e)))),
                        error = function(e) { if (!is.null(.n8_cl)) try(parallel::stopCluster(.n8_cl), silent = TRUE); stop(conditionMessage(e)) })
    .n8_err <- vapply(.n8_res, function(x) !is.null(x$error), logical(1))
    if (any(.n8_err)) { if (!is.null(.n8_cl)) try(parallel::stopCluster(.n8_cl), silent = TRUE)
      stop(sprintf("폴드 작업 실패 %d개 — 첫 오류: %s", sum(.n8_err), .n8_res[[which(.n8_err)[1]]]$error)) }
    .n8_sc <- do.call(rbind, lapply(.n8_res, `[[`, "scores"))
    .n8_rd <- do.call(rbind, lapply(.n8_res, `[[`, "rand"))
    .n8_dt <- do.call(rbind, lapply(.n8_res, `[[`, "detail"))
    message(sprintf("   [4.8] 폴드 작업 완료 (%.1f분) · Gatekeeper 재판정 %s · 후보 중앙 %g [%d, %d] · R 티어 중앙 %g",
                    as.numeric(difftime(Sys.time(), .n8_t0, units = "mins")),
                    paste(names(table(.n8_dt$Gate_Mode)), as.integer(table(.n8_dt$Gate_Mode)), sep = "=", collapse = " · "),
                    stats::median(.n8_dt$N_Cand), min(.n8_dt$N_Cand), max(.n8_dt$N_Cand), stats::median(.n8_dt$N_R)))

    ## 반복별 OOF C-index (규칙 3개 · 무작위 100개)
    .n8_rules <- c("Final", "Surv", "RF")
    .n8_byrep <- do.call(rbind, lapply(seq_len(T2$N_REPEAT), function(r) {
      j <- which(.n8_sc$r == r); d <- .n8_sc[j, , drop = FALSE]
      cr <- vapply(.n8_rules, function(R) .t2_cidx(d$tm, d$st, d[[R]]), numeric(1))
      cx <- vapply(seq_len(ncol(.n8_rd)), function(q) .t2_cidx(d$tm, d$st, .n8_rd[j, q]), numeric(1))
      data.frame(Repeat = r, N = nrow(d), Events = sum(d$st == 1), t(cr), Random_First = cx[1], Random_Mean = mean(cx, na.rm = TRUE),
                 Random_Q025 = stats::quantile(cx, 0.025, na.rm = TRUE, names = FALSE), Random_Q975 = stats::quantile(cx, 0.975, na.rm = TRUE, names = FALSE),
                 P_Rand_Final = (sum(cx >= cr["Final"], na.rm = TRUE) + 1) / (sum(is.finite(cx)) + 1),
                 P_Rand_Surv  = (sum(cx >= cr["Surv"],  na.rm = TRUE) + 1) / (sum(is.finite(cx)) + 1),
                 P_Rand_RF    = (sum(cx >= cr["RF"],    na.rm = TRUE) + 1) / (sum(is.finite(cx)) + 1), check.names = FALSE)
    }))
    ## 대비 ΔC — 환자 부트스트랩 (반복마다 1000회 · 합친 분위수)
    .n8_con <- list(Final_vs_Surv = c("Final", "Surv"), Final_vs_RF = c("Final", "RF"), Surv_vs_RF = c("Surv", "RF"),
                    Final_vs_RandomFirst = c("Final", "Random_First"))
    .n8_boot_task <- function(r) {
      j <- which(.n8_sc$r == r); d <- .n8_sc[j, , drop = FALSE]; d$Random_First <- .n8_rd[j, 1]
      set.seed(T2$SEED + 900000L + r)
      t(vapply(seq_len(T2$N_BOOT), function(b) {
        ib <- sample.int(nrow(d), replace = TRUE)
        cc <- vapply(c("Final", "Surv", "RF", "Random_First"), function(R) .t2_cidx(d$tm[ib], d$st[ib], d[[R]][ib]), numeric(1))
        c(Final_vs_Surv = unname(cc[1] - cc[2]), Final_vs_RF = unname(cc[1] - cc[3]), Surv_vs_RF = unname(cc[2] - cc[3]),
          Final_vs_RandomFirst = unname(cc[1] - cc[4]))
      }, numeric(4)))
    }
    if (!is.null(.n8_cl)) parallel::clusterExport(.n8_cl, c(".n8_sc", ".n8_rd", ".n8_boot_task"), envir = environment())
    .n8_boot <- do.call(rbind, if (is.null(.n8_cl)) lapply(seq_len(T2$N_REPEAT), .n8_boot_task) else
      parallel::parLapplyLB(.n8_cl, seq_len(T2$N_REPEAT), .n8_boot_task))
    if (!is.null(.n8_cl)) { try(parallel::stopCluster(.n8_cl), silent = TRUE); .n8_cl <- NULL }
    .n8_lab <- c(Final = "Final: tier list top 20 (S→R→C)", Surv = "Survival evidence top 20 (Cox p)",
                 RF = "1st-ML RF order top 20", Random_First = "Random 20 (first draw = v2-eval R6)")
    .n8_ctab <- do.call(rbind, lapply(names(.n8_con), function(nm) {
      a <- .n8_con[[nm]][1]; b <- .n8_con[[nm]][2]
      dr <- .n8_byrep[[a]] - .n8_byrep[[b]]
      q <- stats::quantile(.n8_boot[, nm], c(0.025, 0.975), na.rm = TRUE, names = FALSE)
      data.frame(Contrast = nm, Label = sprintf("%s − %s", .n8_lab[a], .n8_lab[b]), Mean_dC = round(mean(dr, na.rm = TRUE), 4),
                 CI95_low = round(q[1], 4), CI95_high = round(q[2], 4), Repeats_dC_gt_0 = sum(dr > 0, na.rm = TRUE),
                 Repeats = T2$N_REPEAT, stringsAsFactors = FALSE)
    }))
    .n8_rtab <- data.frame(Rule = c(.n8_rules, "Random (100 draws)"),
                           Label = c(.n8_lab[.n8_rules], "Random 20 from candidates — 100 draws per fold (standard control)"),
                           Mean_C = round(c(colMeans(.n8_byrep[.n8_rules], na.rm = TRUE), mean(.n8_byrep$Random_Mean, na.rm = TRUE)), 4),
                           SD_C_over_repeats = round(c(apply(.n8_byrep[.n8_rules], 2, stats::sd, na.rm = TRUE), stats::sd(.n8_byrep$Random_Mean, na.rm = TRUE)), 4),
                           Random_Percentile_P = round(c(mean(.n8_byrep$P_Rand_Final), mean(.n8_byrep$P_Rand_Surv), mean(.n8_byrep$P_Rand_RF), NA), 4),
                           stringsAsFactors = FALSE)
    .n8_rtab$Note <- c("P = 무작위 100개 중 이 규칙 이상인 비율 (반복 평균) — 작을수록 무작위보다 낫다", "", "",
                       sprintf("무작위 C 2.5–97.5%% (반복 평균) = %.3f – %.3f", mean(.n8_byrep$Random_Q025), mean(.n8_byrep$Random_Q975)))
    .n8_fs <- .n8_ctab[.n8_ctab$Contrast == "Final_vs_Surv", ]; .n8_fr <- .n8_ctab[.n8_ctab$Contrast == "Final_vs_RF", ]
    .n8_verdict <- sprintf("%s: 시험 환자 C — 최종 %.3f · 생존 단독 %.3f · RF 순 %.3f · 무작위 평균 %.3f. ΔC(최종−생존) %+.4f [%+.4f, %+.4f] · ΔC(최종−RF) %+.4f [%+.4f, %+.4f] · 무작위 대비 P(최종) %.3f. %s",
                           T2$TRACK, .n8_rtab$Mean_C[1], .n8_rtab$Mean_C[2], .n8_rtab$Mean_C[3], .n8_rtab$Mean_C[4],
                           .n8_fs$Mean_dC, .n8_fs$CI95_low, .n8_fs$CI95_high, .n8_fr$Mean_dC, .n8_fr$CI95_low, .n8_fr$CI95_high,
                           .n8_rtab$Random_Percentile_P[1],
                           if (isTRUE(.n8_fs$CI95_low > 0) && isTRUE(.n8_fr$CI95_low > 0)) "최종 목록이 생존 단독 · RF 순보다 시험 환자 예후 구분이 높다 (CI 하한 > 0)" else
                             "최종 목록의 예후 구분이 생존 단독 · RF 순보다 높다는 근거 없음 (CI 가 0 을 포함하거나 음수)")
    .n8_set <- data.frame(Item = c("Track", "Folds x Repeats", "Top N", "Half-sample pairs per fold (R tier)", "Random draws per fold",
                                   "Bootstrap per repeat", "Seed", "Test unit", "Score", "C-index", "Rules identical folds (candidates <= Top N)",
                                   "Comparability", "Minutes"),
                          Value = c(T2$TRACK, sprintf("%d x %d", T2$N_FOLD, T2$N_REPEAT), T2$TOP_N, T2$N_PAIR, T2$N_RAND, T2$N_BOOT, T2$SEED,
                                    "patients (first sample) · event-stratified folds · all samples of training patients",
                                    "equal weights · z by training-fold mean/SD · direction sign(training-fold beta)",
                                    "OOF pooled per repeat · survival::concordance (reverse = TRUE)",
                                    sprintf("%d / %d", sum(.n8_dt$Rules_Identical), nrow(.n8_dt)),
                                    "folds · Surv · RF · Random_First 는 14-BPWV-R_v2_eval_261026.R 의 R3 · R5 · R6 과 같은 계산",
                                    sprintf("%.1f", as.numeric(difftime(Sys.time(), .n8_t0, units = "mins")))),
                          stringsAsFactors = FALSE)
    write_xlsx(list(Verdict = data.frame(Item = "판정 (사전 지정 규칙 · 수치 그대로)", Value = .n8_verdict, stringsAsFactors = FALSE),
                    Rule_C = .n8_rtab, Contrasts = .n8_ctab, ByRepeat = .n8_byrep, Fold_Detail = .n8_dt, Settings = .n8_set),
               file.path(eval_dir, "4.8_2ndTier_Selection_Rules_NestedCV.xlsx"))
    message("   [4.8] ", .n8_verdict)
    tryCatch({
      .n8_pl <- rbind(data.frame(Repeat = .n8_byrep$Repeat, Rule = "Final", C = .n8_byrep$Final),
                      data.frame(Repeat = .n8_byrep$Repeat, Rule = "Survival", C = .n8_byrep$Surv),
                      data.frame(Repeat = .n8_byrep$Repeat, Rule = "RF order", C = .n8_byrep$RF),
                      data.frame(Repeat = .n8_byrep$Repeat, Rule = "Random (mean)", C = .n8_byrep$Random_Mean))
      .n8_pl$Rule <- factor(.n8_pl$Rule, levels = c("Final", "Survival", "RF order", "Random (mean)"))
      p_n8 <- ggplot(.n8_pl, aes(x = Rule, y = C, colour = Rule)) +
        annotate("rect", xmin = -Inf, xmax = Inf, ymin = mean(.n8_byrep$Random_Q025), ymax = mean(.n8_byrep$Random_Q975),
                 alpha = 0.15, fill = "grey40") +
        geom_hline(yintercept = 0.5, linetype = "dashed", colour = "grey50") +
        geom_jitter(width = 0.08, height = 0, size = 2.2, alpha = 0.8) +
        stat_summary(fun = mean, geom = "crossbar", width = 0.4, colour = "black", linewidth = 0.4) +
        scale_colour_manual(values = c("Final" = "#B2182B", "Survival" = "#4DAF4A", "RF order" = "#4981BF", "Random (mean)" = "#777777")) +
        theme_bw() + theme(legend.position = "none") +
        labs(title = sprintf("2nd tier: selection rules on unseen patients (%s)", T2$TRACK),
             subtitle = sprintf("nested CV %d x %d | grey band = random 20 (2.5-97.5%%) | dC Final-Surv %+.3f [%+.3f, %+.3f]",
                                T2$N_FOLD, T2$N_REPEAT, .n8_fs$Mean_dC, .n8_fs$CI95_low, .n8_fs$CI95_high),
             x = NULL, y = "Test-patient C-index (OOF, per repeat)")
      save_triple_combo(p_n8, eval_dir, "4.8_2ndTier_Selection_Rules_NestedCV", width = 8.5, height = 5)
    }, error = function(e) message("   ⚠️ [4.8] 그림 생략: ", conditionMessage(e)))
    second_tier$nested_cv <- list(rule_c = .n8_rtab, contrasts = .n8_ctab, by_repeat = .n8_byrep, fold_detail = .n8_dt, verdict = .n8_verdict)
    message(sprintf("   ✅ [4.8] 4.8_2ndTier_Selection_Rules_NestedCV.xlsx 저장 (%.1f분)", as.numeric(difftime(Sys.time(), .n8_t0, units = "mins"))))
  }, error = function(e) message(" !! [4.8] 2차 선정 규칙 nested CV 실패: ", conditionMessage(e)))
  
  # ==============================================================================
  # [PART 4.9 · 2ND-TIER 261026q] 1차 RF OOF (참조) + 2차 티어 리스트 상위 20 동일 가중 점수 (TRAIN · 고정 가중)
  #   2차에 가중치가 없어 구 4.9(하이브리드 · 궤적 축 · 생존 축 · 동일 가중 비교 + DeLong)는 성립하지 않는다 — 2차 검정은 4.8.
  #   2차 점수 = 상위 20 z 의 합: 분류 방향 sign(logFC) → AUC · PR-AUC / 예후 방향 sign(β) → C-index (생존 코호트 · 환자당 1표본)
  #   주의: 2차 유전자 목록은 TRAIN 생존으로 정했으므로 TRAIN C-index 는 낙관적이다 — 예후 성능은 4.8 nested CV · 외부 코호트로 본다.
  #   o1(1차 OOF)은 4.11 참조값이 읽으므로 구 4.9 와 같은 방식으로 만든다.
  # ==============================================================================
  message("\n-> [PART 4.9] 1st RF OOF (reference) + 2nd-tier top-20 equal-weight score (TRAIN, fixed)...")

  tryCatch({
    .oof_prob <- function(genes) {
      g <- intersect(make.names(genes), colnames(ml_dat))
      if (length(g) < 2) return(NULL)
      d <- ml_dat[, c(g, "Group")]
      d <- d[complete.cases(d), ]
      ctrl_d <- if (exists("cv_index") && is.list(cv_index) && length(cv_index) > 0) {
        trainControl(method = "cv", index = cv_index, classProbs = TRUE,
                     summaryFunction = twoClassSummary, savePredictions = "final")
      } else {
        trainControl(method = "cv", number = 5, classProbs = TRUE,
                     summaryFunction = twoClassSummary, savePredictions = "final")
      }
      set.seed(123)
      fit <- suppressWarnings(caret::train(Group ~ ., data = d, method = "rf",
                                           trControl = ctrl_d, metric = "ROC", tuneLength = 3))
      p <- fit$pred
      if (is.null(p)) return(NULL)
      bt <- fit$bestTune
      for (nm in names(bt)) if (nm %in% colnames(p)) p <- p[p[[nm]] == bt[[nm]], , drop = FALSE]
      a <- stats::aggregate(p$Case, by = list(rowIndex = p$rowIndex), FUN = mean)
      a$obs <- p$obs[match(a$rowIndex, p$rowIndex)]
      a
    }

    g1 <- if (exists("final_genes")) final_genes else NULL
    o1 <- if (!is.null(g1)) .oof_prob(g1) else NULL
    .bp <- if (exists(".bpwv_pair")) .bpwv_pair(20) else NULL
    if (!is.null(.bp)) .bp <- .bp[.bp$Safe %in% colnames(ml_dat), , drop = FALSE]

    if (!is.null(o1) && !is.null(.bp) && nrow(.bp) >= 2) {
      .Z  <- as.matrix(ml_dat[, .bp$Safe, drop = FALSE])
      common_idx <- intersect(o1$rowIndex, seq_len(nrow(ml_dat)))
      obs <- factor(as.character(ml_dat$Group[common_idx]), levels = c("Control", "Case"))
      .S <- list(FirstRF = o1$x[match(common_idx, o1$rowIndex)],
                 Tier2   = as.numeric(.Z[common_idx, , drop = FALSE] %*% .bp$W_Class))
      .R  <- lapply(.S, function(x) pROC::roc(obs, x, levels = c("Control", "Case"), direction = "<", quiet = TRUE))
      .CI <- lapply(.R, function(r) as.numeric(pROC::ci.auc(r)))
      .fr  <- if (exists(".bpwv_surv_frame")) .bpwv_surv_frame(meta, rownames(ml_dat)[common_idx]) else NULL
      .nev <- if (is.null(.fr)) 0 else sum(.fr$e)
      .Cp  <- if (!is.null(.fr) && .nev >= 10)
        .bpwv_c(.fr$t, .fr$e, as.numeric(.Z[common_idx, , drop = FALSE][.fr$idx, , drop = FALSE] %*% .bp$W_Prog)) else NA_real_
      .pos <- if (sum(obs == "Control") < sum(obs == "Case")) "Control" else "Case"
      ybin <- as.integer(obs == .pos)
      .or  <- function(x) if (.pos == "Control") -x else x
      .PR  <- vapply(.S, function(x) tryCatch(MLmetrics::PRAUC(.or(x), ybin), error = function(e) NA_real_), numeric(1))
      .trk <- if (exists("T2")) T2$TRACK else get0("trk_str", ifnotfound = "")
      auc_tbl <- data.frame(
        Model = c("1st_FinalMarker_RF (OOF reference)", "2nd_Tier_Top20_EqualWeight (TRAIN, fixed)"),
        N_Genes = c(length(intersect(make.names(g1), colnames(ml_dat))), nrow(.bp)),
        N_Samples = length(common_idx),
        AUC = round(vapply(.CI, `[`, numeric(1), 2), 4),
        CI_low = round(vapply(.CI, `[`, numeric(1), 1), 4), CI_high = round(vapply(.CI, `[`, numeric(1), 3), 4),
        PR_AUC = round(.PR, 4), PR_Positive = .pos,
        C_Index_Prognostic = c(NA_real_, round(.Cp, 4)), C_Events = c(NA, .nev),
        Evaluation = c("out_of_fold (patient-level grouped CV, RF on final markers)",
                       "fixed equal weights; AUC = sign(logFC) score · C-index = sign(beta) score; genes chosen with TRAIN survival -> TRAIN C-index optimistic"),
        Track = .trk, stringsAsFactors = FALSE)
      write_xlsx(list(AUC_with_CI = auc_tbl,
                      Tier2_Top20 = data.frame(Gene = .bp$Gene, Tier = .bp$Tier, W_Class_signLogFC = .bp$W_Class,
                                               W_Prog_signBeta = .bp$W_Prog, stringsAsFactors = FALSE)),
                 file.path(eval_dir, "4.9_AUC_CI_1st_vs_2ndTier.xlsx"))

      .col <- c(FirstRF = "#999999", Tier2 = "#B2182B")
      .nm  <- c(FirstRF = "1st: final-marker RF, OOF", Tier2 = "2nd: tier-list top 20, equal weights (TRAIN)")
      rlab <- stats::setNames(sprintf("%s (AUC %.3f)", .nm[names(.S)], vapply(.CI, `[`, numeric(1), 2)), names(.S))
      roc_dat <- do.call(rbind, lapply(names(.S), function(k)
        data.frame(FPR = 1 - .R[[k]]$specificities, TPR = .R[[k]]$sensitivities, Model = unname(rlab[k]))))
      p_roc2 <- ggplot(roc_dat, aes(x = FPR, y = TPR, colour = Model)) +
        geom_path(linewidth = 1.0) +
        geom_abline(slope = 1, intercept = 0, linetype = "dashed", colour = "grey60") +
        coord_equal(xlim = c(0, 1), ylim = c(0, 1)) +
        scale_colour_manual(values = stats::setNames(.col[names(.S)], rlab[names(.S)])) +
        annotate("text", x = 0.40, y = 0.12, hjust = 0, size = 3.0, colour = "grey15",
                 label = sprintf("2nd C-index (sign beta, TRAIN) %s | events %d",
                                 if (is.finite(.Cp)) sprintf("%.3f", .Cp) else "NA", .nev)) +
        labs(title = sprintf("1st ML vs 2nd tier%s", if (nzchar(.trk)) paste0(" | ", .trk) else ""),
             subtitle = sprintf("2nd = fixed equal weights (not OOF); 1st = grouped-CV reference  |  n = %d", length(common_idx)),
             x = "1 - Specificity", y = "Sensitivity") +
        theme_bw() +
        theme(legend.position = "bottom", legend.direction = "vertical", legend.title = element_blank(),
              plot.title = element_text(face = "bold"))
      save_triple_combo(p_roc2, eval_dir, "4.9_ROC_Overlay_1st_vs_2nd", width = 6.8, height = 7.5)

      .pr_df <- function(score, yb, lab) {
        o <- order(-score); yy <- yb[o]
        tp <- cumsum(yy); fp <- cumsum(1 - yy)
        data.frame(Recall = tp / sum(yy), Precision = tp / (tp + fp), Model = lab)
      }
      prev <- mean(ybin)
      plab <- stats::setNames(sprintf("%s (PR-AUC %.3f)", .nm[names(.S)], .PR), names(.S))
      pr_dat <- do.call(rbind, lapply(names(.S), function(k) .pr_df(.or(.S[[k]]), ybin, unname(plab[k]))))
      p_pr <- ggplot(pr_dat, aes(x = Recall, y = Precision, colour = Model)) +
        geom_path(linewidth = 1.0) +
        geom_hline(yintercept = prev, linetype = "dashed", colour = "grey50") +
        annotate("text", x = 0.02, y = prev, vjust = -0.6, hjust = 0, size = 3, colour = "grey40",
                 label = sprintf("baseline (prevalence) = %.3f", prev)) +
        coord_cartesian(xlim = c(0, 1), ylim = c(0, 1)) +
        scale_colour_manual(values = stats::setNames(.col[names(.S)], plab[names(.S)])) +
        labs(title = sprintf("Precision-Recall: 1st ML vs 2nd tier%s", if (nzchar(.trk)) paste0(" | ", .trk) else ""),
             subtitle = sprintf("Positive class = %s (minority)  |  n = %d  |  positives = %d (%.1f%%)",
                                .pos, length(ybin), sum(ybin), 100 * prev),
             x = "Recall (Sensitivity)", y = "Precision (PPV)") +
        theme_bw() +
        theme(legend.position = "bottom", legend.direction = "vertical", legend.title = element_blank(),
              plot.title = element_text(face = "bold"))
      save_triple_combo(p_pr, eval_dir, "4.9_PR_Curve_1st_vs_2nd", width = 6.8, height = 7)
      message(sprintf("   [4.9] AUC 1차 RF OOF %.3f · 2차 티어 상위 20 (TRAIN) %.3f | 2차 C-index (sign β, TRAIN) %s · 사건 %d",
                      .CI$FirstRF[2], .CI$Tier2[2], if (is.finite(.Cp)) sprintf("%.3f", .Cp) else "NA", .nev))
    } else {
      message("   ⚠️ [4.9] 1차 OOF 또는 2차 상위 목록(유전자 2개 이상)을 만들 수 없음 — 생략")
    }
  }, error = function(e) warning("🚨 [4.9] 1st vs 2nd-tier error: ", e$message))
  
  
  
  # ==============================================================================
  # [PART 4.10] 코호트 교란 감사 — 최종 마커가 배치 신호를 타고 있는가
  #   ComBat 을 TRAIN 에만 적용했으므로(P-16), 마커가 생물 신호가 아니라
  #   코호트 아티팩트를 학습했을 가능성을 직접 확인한다.
  #   Group 을 하나로 고정(Case)한 뒤 코호트 소속을 예측해 본다.
  #   one-vs-rest AUC 가 0.5 근처여야 정상. 0.8 이상이면 배치 신호 혼입.
  # ==============================================================================
  message("\n-> [PART 4.10] Cohort Confounding Audit (batch signal check)...")
  
  tryCatch({
    stopifnot("final_genes 없음" = exists("final_genes"))
    g <- intersect(make.names(final_genes), colnames(ml_dat))
    if (length(g) < 2) stop("최종 마커 2개 미만")
    
    coh_col <- if ("Cohort_ID" %in% colnames(meta)) "Cohort_ID" else if ("Batch" %in% colnames(meta)) "Batch" else NA
    if (is.na(coh_col)) stop("meta 에 Cohort_ID / Batch 컬럼 없음")
    
    aud <- data.frame(Sample = rownames(ml_dat), Grp = ml_dat$Group, stringsAsFactors = FALSE)
    aud$Cohort <- meta[[coh_col]][match(aud$Sample, meta$Sample)]
    aud <- aud[aud$Grp == "Case" & !is.na(aud$Cohort), ]          # Group 고정
    
    keep_coh <- names(table(aud$Cohort))[table(aud$Cohort) >= 10]  # 표본 10개 이상만
    aud <- aud[aud$Cohort %in% keep_coh, ]
    
    if (length(keep_coh) < 2) {
      message("   ⚠️ [4.10] 표본 10개 이상 코호트가 2개 미만 — 감사 생략")
    } else {
      X <- ml_dat[aud$Sample, g, drop = FALSE]
      res <- data.frame()
      for (ch in keep_coh) {
        y <- factor(ifelse(aud$Cohort == ch, "Target", "Rest"), levels = c("Rest", "Target"))
        if (length(unique(y)) < 2) next
        d <- cbind(X, Y = y)
        set.seed(123)
        fit <- suppressWarnings(caret::train(
          Y ~ ., data = d, method = "rf", tuneLength = 2, metric = "ROC",
          trControl = trainControl(method = "cv", number = 5, classProbs = TRUE,
                                   summaryFunction = twoClassSummary,
                                   savePredictions = "final")))
        p <- fit$pred; bt <- fit$bestTune
        for (nm in names(bt)) if (nm %in% colnames(p)) p <- p[p[[nm]] == bt[[nm]], , drop = FALSE]
        a <- stats::aggregate(p$Target, by = list(rowIndex = p$rowIndex), FUN = mean)
        o <- p$obs[match(a$rowIndex, p$rowIndex)]
        auc_ch <- as.numeric(pROC::auc(pROC::roc(o, a$x, levels = c("Rest","Target"),
                                                 direction = "<", quiet = TRUE)))
        res <- rbind(res, data.frame(
          Cohort = ch, N = sum(aud$Cohort == ch), OvR_AUC = round(auc_ch, 4),
          Verdict = dplyr::case_when(auc_ch >= 0.90 ~ "CRITICAL_batch_signal",
                                     auc_ch >= 0.80 ~ "WARN_batch_signal",
                                     TRUE           ~ "ok")))
      }
      
      if (nrow(res) > 0) {
        print(res)
        write_xlsx(list(Cohort_Confounding = res,
                        Meta = data.frame(
                          Item = c("Group_fixed_to", "N_markers", "Cohort_column", "Interpretation"),
                          Value = c("Case", length(g), coh_col,
                                    "OvR AUC ~0.5 = 배치 신호 없음 / >=0.8 경고 / >=0.9 마커 재검토"))),
                   file.path(eval_dir, "4.10_Cohort_Confounding_Audit.xlsx"))
        
        # [PLOT-COHORT] 코호트별 one-vs-rest AUC. 0.5 근처여야 정상.
        p_coh <- ggplot(res, aes(x = reorder(Cohort, -OvR_AUC), y = OvR_AUC, fill = Verdict)) +
          geom_col(width = 0.6, colour = "black") +
          geom_hline(yintercept = 0.5, linetype = "dashed", colour = "grey40") +
          geom_hline(yintercept = 0.8, linetype = "dotted", colour = "#E41A1C", linewidth = 0.9) +
          annotate("text", x = Inf, y = 0.8, hjust = 1.05, vjust = -0.5, size = 3,
                   colour = "#E41A1C", label = "warning threshold (0.80)") +
          geom_text(aes(label = sprintf("%.3f\n(n=%d)", OvR_AUC, N)),
                    vjust = -0.25, size = 3.2, fontface = "bold") +
          scale_fill_manual(values = c("ok" = "#7FB069",
                                       "WARN_batch_signal" = "#F2A950",
                                       "CRITICAL_batch_signal" = "#E41A1C"),
                            drop = FALSE) +
          coord_cartesian(ylim = c(0, 1.15)) +
          labs(title = "Cohort Confounding Audit: do final markers encode batch?",
               subtitle = sprintf("One-vs-rest cohort classification within Group = Case  |  %d markers  |  AUC ~0.5 = no batch signal",
                                  length(g)),
               x = "Cohort", y = "One-vs-rest AUC") +
          theme_bw() +
          theme(legend.position = "bottom", legend.title = element_blank(),
                axis.text.x = element_text(face = "bold", angle = 15, hjust = 1),
                plot.title = element_text(face = "bold"))
        
        save_triple_combo(p_coh, eval_dir, "4.10_Cohort_Confounding_Plot", width = 8, height = 6)
        message("   ✅ [PLOT-COHORT] 4.10_Cohort_Confounding_Plot 저장 완료")
        n_bad <- sum(res$OvR_AUC >= 0.80, na.rm = TRUE)
        if (n_bad > 0)
          warning(sprintf("⚠️ [4.10] 코호트 %d개에서 OvR AUC >= 0.80 — 최종 마커에 배치 신호 혼입 가능", n_bad))
      }
    }
  }, error = function(e) warning("🚨 Cohort Confounding Audit Error: ", e$message))

  # ==============================================================================
  # [PART 4.11] 누수 제거 내부 재평가 (Nested CV) + ComBat 민감도 — [NESTED-CV] [SENS-COMBAT]
  #   왜: 토너먼트의 DEG 풀과 특징 선택(run_fs)은 TRAIN 전체에서 만든 뒤 CV 를 돌렸다. 검증 fold 의
  #       정보가 이미 유전자 선택에 들어가 있어 CV AUC 가 부풀려진다 (selection bias;
  #       Ambroise & McLachlan, PNAS 2002). 앙상블 AUC 는 학습 표본 재예측값이다.
  #       [261031r] 주 분석 보정은 원발 기준 정렬(라벨 미주입)로 바뀌었다. 구 ComBat(mod = ~Group) 의 라벨 주입은
  #       15 독립 평가에서 확인 (코호트 안 순열 AUC N-P 0.97 · N-R 1.00; Nygaard et al., Biostatistics 2016).
  #   무엇: 토너먼트와 최종 마커는 그대로 둔다. 1차 ML 챔피언의 '만드는 법'(구성 조합 · FS · 분류기 ·
  #       투표 방식)만 고정하고, 토너먼트와 같은 환자 단위 fold 마다 DEG → 특징 선택 → 분류기를
  #       학습 fold 에서만 처음부터 다시 수행해 시험 fold 를 예측한다 (튜닝 CV 도 학습 fold 안 · 환자 단위).
  #     A = 주 분석 데이터(원발 기준 정렬 · 라벨 미주입) → 특징 선택 누수 제거 (보정 단계의 라벨 누수는 없음)
  #     B = ComBat mod = NULL (같은 표본 · CGGA 병합 배치) → 다른 보정 방식 민감도
  #     + TRAIN 전체 DEG 를 A · B 로 다시 계산해 최종 마커가 B 에서도 유지되는지 비교
  #   남는 한계: 200여 조합 중 챔피언을 고른 것 자체의 낙관 편향은 남는다 → 성능 근거는 외부 locked 검증.
  # ==============================================================================
  NESTED_CV_RUN  <- TRUE    # FALSE 면 건너뜀 (트랙당 수십 분)
  NESTED_CV_SENS <- TRUE    # B: Group 공변량 없는 ComBat 민감도
  message("\n-> [PART 4.11] Nested CV 재평가 + ComBat 민감도 ...")
  if (isTRUE(NESTED_CV_RUN)) tryCatch({
    .nc_t0 <- Sys.time()

    ## ── 0. 챔피언의 '만드는 법' 고정 ──
    .nc_members <- if (grepl("^Ens \\[", final_model_name)) {
      if (grepl("1_The_Elites", final_model_name)) pool_elites
      else if (grepl("2_Diverse_LinClf", final_model_name)) pool_diverse
      else if (grepl("3_FS_Diverse_Linear", final_model_name)) pool_fs_diverse
      else if (grepl("4_Simplicity_Linear", final_model_name)) pool_simple
      else character()
    } else final_model_name
    .nc_vote <- if (grepl("SoftWeight", final_model_name)) "SoftWeight" else
      if (grepl("HardVote", final_model_name)) "HardVote" else
        if (grepl("SoftSimple", final_model_name)) "SoftSimple" else "Single"
    .nc_recipe <- results_log[match(.nc_members, results_log$Model), c("Model", "FS", "Clf"), drop = FALSE]
    .nc_recipe <- .nc_recipe[!is.na(.nc_recipe$Model) & .nc_recipe$FS != "Ensemble", , drop = FALSE]
    if (!nrow(.nc_recipe)) stop(sprintf("챔피언 '%s' 의 구성 조합을 찾지 못함", final_model_name))
    message(sprintf("   [4.11] 챔피언 %s | 투표 %s | 구성 %d개: %s", final_model_name, .nc_vote,
                    nrow(.nc_recipe), paste(.nc_recipe$Model, collapse = " ; ")))

    ## ── 1. 공통 부품 ──
    .nc_grp   <- factor(as.character(ml_dat_raw$Group), levels = c("Control", "Case"))
    .nc_smp   <- rownames(ml_dat_raw)
    .nc_pid   <- meta$PatientID[match(.nc_smp, meta$Sample)]
    .nc_coh   <- if ("Cohort_ID" %in% colnames(meta)) as.character(meta$Cohort_ID[match(.nc_smp, meta$Sample)]) else rep("all", length(.nc_smp))   # [WITHIN-AUC 261031r]
    .nc_within <- function(s, ok) {                     # 두 군을 모두 가진 코호트 안 AUC · (사례 × 대조) 쌍 수 가중 — 코호트 구성 몫을 뺀 값
      a <- 0; w <- 0
      for (cc in unique(.nc_coh[ok])) {
        i <- which(ok & .nc_coh == cc); y <- .nc_grp[i]
        if (sum(y == "Case") < 2 || sum(y == "Control") < 2) next
        wi <- sum(y == "Case") * sum(y == "Control")
        a <- a + wi * as.numeric(pROC::auc(pROC::roc(y, s[i], levels = c("Control", "Case"), direction = "<", quiet = TRUE)))
        w <- w + wi
      }
      if (w == 0) NA_real_ else a / w
    }
    .nc_outer <- cv_index                                   # 토너먼트와 같은 환자 단위 fold (학습 행 번호)
    .nc_deg <- function(E, smp, grp) {                      # E: 유전자 × 샘플 log2, 대비 = Case − Control
      g <- factor(as.character(grp), levels = c("Control", "Case"))
      fit <- limma::eBayes(limma::lmFit(as.matrix(E[, smp, drop = FALSE]), stats::model.matrix(~ g)))
      tt <- limma::topTable(fit, coef = 2, number = Inf, sort.by = "none")
      data.frame(Gene = rownames(tt), logFC = tt$logFC, P.Value = tt$P.Value, adj.P.Val = tt$adj.P.Val,
                 stringsAsFactors = FALSE)
    }
    .nc_pool <- function(dg, cols) {                        # 원래 Biological Funnel 과 같은 기준 · 순서
      sg <- dg[!is.na(dg$adj.P.Val) & dg$adj.P.Val < 0.05 & abs(dg$logFC) > 1.0, , drop = FALSE]
      up <- sg[sg$logFC > 0, , drop = FALSE]; up <- up[order(-up$logFC), , drop = FALSE]
      dn <- sg[sg$logFC < 0, , drop = FALSE]; dn <- dn[order(dn$logFC), , drop = FALSE]
      pool <- intersect(make.names(unique(c(up$Gene, dn$Gene))), cols)
      if (length(pool) < 2) pool <- intersect(make.names(head(dg$Gene[order(dg$P.Value)], 50)), cols)
      pool
    }
    .nc_ctrl <- function(tr) {                              # 학습 fold 안 환자 단위 튜닝 CV
      pid <- .nc_pid[tr]
      k <- max(2, min(5, length(unique(pid)), floor(min(table(.nc_grp[tr])))))
      trainControl(method = "cv", index = caret::groupKFold(pid, k = k), classProbs = TRUE,
                   summaryFunction = twoClassSummary, savePredictions = "final", allowParallel = TRUE)
    }
    .nc_run <- function(E, M, label) {                      # E: 유전자 × 샘플 log2 · M: 샘플 × 유전자 z (+Group)
      oof <- rep(NA_real_, nrow(M)); fold_id <- rep(NA_integer_, nrow(M)); per_fold <- list()
      for (k in seq_along(.nc_outer)) {
        tr <- .nc_outer[[k]]; te <- setdiff(seq_len(nrow(M)), tr)
        pool <- .nc_pool(.nc_deg(E, .nc_smp[tr], .nc_grp[tr]), setdiff(colnames(M), "Group"))
        ctrl_k <- .nc_ctrl(tr)
        preds <- list(); aucs <- c(); nfeat <- c()
        for (j in seq_len(nrow(.nc_recipe))) {
          fs_m <- .nc_recipe$FS[j]; clf_m <- .nc_recipe$Clf[j]; nm <- .nc_recipe$Model[j]
          d_tr <- M[tr, c(pool, "Group"), drop = FALSE]
          sel <- if (fs_m != "None") run_fs(fs_m, d_tr) else pool
          sel <- setdiff(sel, "Group")
          if (length(sel) < 2) sel <- head(pool, 5)
          res <- run_clf(clf_m, d_tr[, c(sel, "Group"), drop = FALSE], ctrl_k)
          if (is.null(res$model)) next
          p <- tryCatch(as.numeric(predict(res$model, M[te, c(sel, "Group"), drop = FALSE], type = "prob")[, "Case"]),
                        error = function(e) NULL)
          if (is.null(p) || length(p) != length(te)) next
          preds[[nm]] <- p; aucs[nm] <- res$auc; nfeat[nm] <- length(sel)
        }
        if (length(preds)) {
          P <- do.call(cbind, preds)
          oof[te] <- switch(.nc_vote,
                            SoftWeight = { w <- aucs[colnames(P)]; w[!is.finite(w) | w <= 0] <- 1
                                           as.numeric(P %*% (w / sum(w))) },
                            HardVote   = rowMeans(P > 0.5),
                            rowMeans(P))
          fold_id[te] <- k
        }
        auc_k <- if (length(preds) && length(unique(.nc_grp[te])) == 2)
          as.numeric(pROC::auc(pROC::roc(.nc_grp[te], oof[te], levels = c("Control", "Case"),
                                         direction = "<", quiet = TRUE))) else NA_real_
        per_fold[[k]] <- data.frame(Scenario = label, Fold = k, N_train = length(tr), N_test = length(te),
                                    DEG_pool = length(pool), Members_ok = length(preds),
                                    Members_total = nrow(.nc_recipe),
                                    Features = paste(sprintf("%s=%d", names(nfeat), nfeat), collapse = " ; "),
                                    AUC_fold = round(auc_k, 4), stringsAsFactors = FALSE)
        message(sprintf("   [4.11 %s] fold %d/%d: DEG 풀 %d · 구성 %d/%d · fold AUC %s", label, k,
                        length(.nc_outer), length(pool), length(preds), nrow(.nc_recipe),
                        ifelse(is.na(auc_k), "NA", sprintf("%.3f", auc_k))))
      }
      ok <- !is.na(oof)
      if (sum(ok) < 10 || length(unique(.nc_grp[ok])) < 2) stop(sprintf("%s: 예측 가능한 fold 없음", label))
      ci <- as.numeric(pROC::ci.auc(pROC::roc(.nc_grp[ok], oof[ok], levels = c("Control", "Case"),
                                              direction = "<", quiet = TRUE)))
      list(summary = data.frame(Scenario = label, AUC = round(ci[2], 4), CI_low = round(ci[1], 4),
                                CI_high = round(ci[3], 4), N = sum(ok), N_Case = sum(.nc_grp[ok] == "Case"),
                                N_Control = sum(.nc_grp[ok] == "Control"), AUC_Within_Cohort = round(.nc_within(oof, ok), 4), stringsAsFactors = FALSE),
           per_fold = dplyr::bind_rows(per_fold),
           oof = data.frame(Scenario = label, Sample = .nc_smp, Group = as.character(.nc_grp), Fold = fold_id,
                            Score = oof, stringsAsFactors = FALSE))
    }

    ## ── 2. A: 주 분석 데이터 ──
    .nc_res <- list(A = .nc_run(expr, ml_dat_raw, "A_Align_Anchor"))

    ## ── 3. B: Group 공변량 없는 ComBat 데이터 + 마커 유지 비교 ──
    .nc_ret <- NULL; .nc_conc <- NULL; .nc_EB <- NULL
    .nc_nm_file <- file.path(data_dir, "Combined_Expr_TRAIN_ComBatNoMod.rds")
    if (isTRUE(NESTED_CV_SENS)) tryCatch({
      if (!file.exists(.nc_nm_file)) stop("ComBatNoMod 파일 없음 — Part 1 [SENS-COMBAT] 이 먼저 실행돼야 한다")
      .nc_EB <- readRDS(.nc_nm_file); colnames(.nc_EB) <- gsub("\\.", "-", colnames(.nc_EB))
      if (!all(colnames(expr) %in% colnames(.nc_EB))) stop("ComBatNoMod 판의 샘플이 주 분석과 다름")
      .g_ok <- intersect(rownames(expr), rownames(.nc_EB))
      .nc_EB <- .nc_EB[.g_ok, colnames(expr), drop = FALSE]
      .zb <- t(scale(t(.nc_EB))); .zb[!is.finite(.zb)] <- 0          # 주 분석 expr_scaled 와 같은 방식
      .MB <- as.data.frame(t(.zb))[.nc_smp, , drop = FALSE]
      colnames(.MB) <- make.names(.g_ok, unique = TRUE)
      .MB$Group <- ml_dat_raw$Group
      .nc_res$B <- .nc_run(.nc_EB, .MB, "B_ComBat_NoGroup")
      rm(.zb, .MB)

      .dA <- .nc_deg(expr, .nc_smp, .nc_grp); .dB <- .nc_deg(.nc_EB, .nc_smp, .nc_grp)
      .dB <- .dB[match(.dA$Gene, .dB$Gene), ]
      .sA <- !is.na(.dA$adj.P.Val) & .dA$adj.P.Val < 0.05 & abs(.dA$logFC) > 1
      .sB <- !is.na(.dB$adj.P.Val) & .dB$adj.P.Val < 0.05 & abs(.dB$logFC) > 1
      .safe <- make.names(.dA$Gene)
      .mk <- unique(make.names(as.character(get0("final_genes", ifnotfound = character()))))
      .ix <- match(.mk, .safe)
      .nc_ret <- data.frame(Gene = .dA$Gene[.ix], Marker = .mk,
                            logFC_A = round(.dA$logFC[.ix], 3), adjP_A = signif(.dA$adj.P.Val[.ix], 3), Sig_A = .sA[.ix],
                            logFC_B = round(.dB$logFC[.ix], 3), adjP_B = signif(.dB$adj.P.Val[.ix], 3), Sig_B = .sB[.ix],
                            Same_Direction = sign(.dA$logFC[.ix]) == sign(.dB$logFC[.ix]),
                            stringsAsFactors = FALSE)
      .nc_ret$Retained_in_B <- .nc_ret$Sig_B & .nc_ret$Same_Direction
      .feat <- unique(make.names(unlist(feature_lists[.nc_recipe$Model])))
      .fx <- match(.feat, .safe); .fx <- .fx[!is.na(.fx)]
      .ov <- sum(.sA & .sB)
      .nc_conc <- data.frame(
        Item = c("Sig_DEG_A", "Sig_DEG_B", "Overlap", "Jaccard", "Direction_agree_in_overlap",
                 "Spearman_logFC_all_genes", "Final_markers_retained_in_B", "Champion_features_retained_in_B"),
        Value = c(sum(.sA), sum(.sB), .ov, round(.ov / max(1, sum(.sA | .sB)), 3),
                  round(mean(sign(.dA$logFC[.sA & .sB]) == sign(.dB$logFC[.sA & .sB])), 3),
                  round(suppressWarnings(stats::cor(.dA$logFC, .dB$logFC, method = "spearman", use = "complete.obs")), 3),
                  sprintf("%d / %d", sum(.nc_ret$Retained_in_B, na.rm = TRUE), nrow(.nc_ret)),
                  sprintf("%d / %d", sum(.sB[.fx] & sign(.dA$logFC[.fx]) == sign(.dB$logFC[.fx]), na.rm = TRUE),
                          length(.fx))),
        stringsAsFactors = FALSE)
    }, error = function(e) message("   ⚠️ [4.11] B(민감도) 미실행: ", e$message))

    ## ── 4. 비교용 참조값 (누수 포함) ──
    .nc_ref_lb <- results_log$AUC[match(final_model_name, results_log$Model)]
    .nc_ref_49 <- tryCatch(if (exists("o1") && is.data.frame(o1) && all(c("obs", "x") %in% names(o1)))
      as.numeric(pROC::auc(pROC::roc(factor(o1$obs, levels = c("Control", "Case")), o1$x,
                                     levels = c("Control", "Case"), direction = "<", quiet = TRUE))) else NA_real_,
      error = function(e) NA_real_)
    .nc_sum <- dplyr::bind_rows(c(
      unname(lapply(.nc_res, `[[`, "summary")),
      list(data.frame(Scenario = c("REF_Leaderboard (앙상블=재대입 · 단일=특징 사전선택 CV)",
                              "REF_PART4.9_OOF (final_genes 사전선택 · RF)"),
                 AUC = round(c(.nc_ref_lb, .nc_ref_49), 4), stringsAsFactors = FALSE))))

    write_xlsx(list(
      Summary          = .nc_sum,
      Per_Fold         = dplyr::bind_rows(unname(lapply(.nc_res, `[[`, "per_fold"))),
      OOF_Predictions  = dplyr::bind_rows(unname(lapply(.nc_res, `[[`, "oof"))),
      Recipe           = data.frame(Champion = final_model_name, Vote = .nc_vote, .nc_recipe, stringsAsFactors = FALSE),
      Marker_Retention = if (is.null(.nc_ret)) data.frame(Note = "B 미실행") else .nc_ret,
      DEG_Concordance  = if (is.null(.nc_conc)) data.frame(Note = "B 미실행") else .nc_conc,
      Method = data.frame(
        Item = c("Outer_folds", "Inner_tuning", "In_fold_steps", "A", "B", "Vote_weights", "Residual_optimism", "Reading_B", "Within_cohort"),
        Detail = c("토너먼트와 같은 환자 단위 fold (cv_index · 코호트 × 군 층화 — CV-STRAT 261031r)",
                   "학습 fold 안에서 환자 단위 groupKFold (최대 5)",
                   "limma DEG(adj.P<0.05, |logFC|>1, Case−Control) → 구성 조합별 run_fs → run_clf → 시험 fold 예측",
                   "주 분석 TRAIN (원발 기준 정렬 · 라벨 미주입 · ALIGN-P 261031r) — 특징 선택 누수 제거",
                   "같은 TRAIN 분석 표본 · CGGA 병합 배치의 ComBat mod = NULL — 다른 보정 방식 민감도 (라벨 미사용)",
                   "SoftWeight 는 학습 fold 내부 튜닝 CV AUC 로 가중 (전체 데이터 AUC 미사용)",
                   "챔피언 조합과 투표 방식은 전체 TRAIN 토너먼트에서 골랐다 — 그 선택의 낙관 편향은 남음",
                   "B≈A: 보정 방식에 둔감 / B≪A: 군·코호트 불균형 탓에 ComBat(mod = NULL) 이 실제 신호도 일부 지웠을 수 있음 (P-R 은 코호트 안 1:1 이라 영향 작음) — 단정 불가",
                   "AUC_Within_Cohort = 두 군을 모두 가진 코호트 안에서만 잰 AUC 의 쌍 수 가중 평균. 정렬 뒤에도 코호트를 알아볼 수 있으면 코호트 구성(정상 · 재발이 일부 코호트에만)이 통합 AUC 를 올린다 — N-P · N-R 의 성능 근거는 이 값과 LOCO"),
        stringsAsFactors = FALSE)
    ), file.path(eval_dir, "4.11_Nested_CV_and_ComBat_Sensitivity.xlsx"))

    message(sprintf("   ✅ [4.11] Nested AUC — A %s%s | 참조(누수 포함): 리더보드 %s · 4.9 OOF %s | %.0f분",
                    with(.nc_res$A$summary, sprintf("%.3f (%.3f–%.3f) · 코호트 안 %s", AUC, CI_low, CI_high, ifelse(is.na(AUC_Within_Cohort), "NA", sprintf("%.3f", AUC_Within_Cohort)))),
                    if (!is.null(.nc_res$B)) with(.nc_res$B$summary, sprintf(" · B %.3f (%.3f–%.3f) · 코호트 안 %s", AUC, CI_low, CI_high, ifelse(is.na(AUC_Within_Cohort), "NA", sprintf("%.3f", AUC_Within_Cohort)))) else "",
                    ifelse(is.na(.nc_ref_lb), "NA", sprintf("%.3f", .nc_ref_lb)),
                    ifelse(is.na(.nc_ref_49), "NA", sprintf("%.3f", .nc_ref_49)),
                    as.numeric(difftime(Sys.time(), .nc_t0, units = "mins"))))
    if (!is.null(.nc_conc))
      message(sprintf("   [4.11] 최종 마커 B 유지: %s · 챔피언 특징 B 유지: %s",
                      .nc_conc$Value[.nc_conc$Item == "Final_markers_retained_in_B"],
                      .nc_conc$Value[.nc_conc$Item == "Champion_features_retained_in_B"]))
  }, error = function(e) message(" !! [4.11] Nested CV 재평가 실패: ", e$message))
  
  # ======================================================================================= ###
  # ### [PART 5] Final Deliverables 저장 (외부 검증 Script 20 연동용)
  # ======================================================================================= ###
  message("\n=========================================================================")
  message("### [PART 5] Saving Final Deliverables for External Validation ###")
  message("=========================================================================")
  
  deliverables_dir <- file.path(root_dir, "99_Final_Deliverables")
  dir.create(deliverables_dir, recursive = TRUE, showWarnings = FALSE)
  
  saveRDS(list(champion_name=final_model_name, champion_model_obj=top_model_objs[[final_model_name]], all_base_models=top_model_objs, feature_lists=feature_lists, pool_elites=pool_elites, pool_diverse=pool_diverse, pool_fs_diverse=pool_fs_diverse, pool_simple=pool_simple, results_log=results_log, cv_folds=cv_folds), file.path(deliverables_dir, "01_FirstML_GrandChampion.rds"))
  saveRDS(list(raw_final_genes=raw_final_genes, final_genes=final_genes, surv_check_df=surv_check_df, final_marker_flags=final_marker_flags), file.path(deliverables_dir, "02_Gatekeeper_Results.rds"))
  if(exists("second_tier")) saveRDS(second_tier, file.path(deliverables_dir, "03_SecondML_TierList.rds"))   # [2ND-TIER 261026q] 구 03_SecondML_BPWV28.rds (수식 가중 · 하이브리드 점수) 대체
  saveRDS(list(deg_res=deg_res, deg_pool_genes_safe=deg_pool_genes_safe, final_ml_pool_safe=final_ml_pool_safe), file.path(deliverables_dir, "04_DEG_and_Markers.rds"))
  saveRDS(list(ml_dat=ml_dat, meta=meta, expr_rownames=rownames(expr), train_samples=rownames(ml_dat)), file.path(deliverables_dir, "05_Training_Context.rds"))
  
  # ======================================================================================= ###
  # ### [LOCKED FORMULA VALIDATION PATCH] TRAIN 확정 수식/모델 -> TEST/GEO 독립 적용          ###
  # ======================================================================================= ###
  message("\n--- [Locked Validation] Applying TRAIN-fixed formulas to TEST/GEO cohorts ---")
  
  eval_final_dir <- file.path(eval_dir, "5_Final_Locked_Formula_GEO_Validation")
  dir.create(eval_final_dir, recursive = TRUE, showWarnings = FALSE)
  
  tryCatch({
    # 원칙:
    # 1) GEO에서는 feature selection, model fitting, threshold tuning을 수행하지 않는다.
    # 2) 1st ML은 TRAIN에서 학습된 caret 모델/앙상블 객체만 predict()에 사용한다.
    # 3) 2nd BPWV는 TRAIN에서 확정된 gene weight vector만 선형 risk score로 적용한다.
    
    as_metric <- function(x) {
      x <- suppressWarnings(as.numeric(x))
      if(length(x) == 0 || all(is.na(x))) return(NA_real_)
      x[1]
    }
    
    get_locked_ensemble_members <- function(model_name) {
      if(!is.character(model_name) || length(model_name) == 0) return(character())
      if(grepl("1_The_Elites", model_name) && exists("pool_elites")) return(pool_elites)
      if(grepl("2_Diverse_LinClf", model_name) && exists("pool_diverse")) return(pool_diverse)
      if(grepl("3_FS_Diverse_Linear", model_name) && exists("pool_fs_diverse")) return(pool_fs_diverse)
      if(grepl("4_Simplicity_Linear", model_name) && exists("pool_simple")) return(pool_simple)
      character()
    }
    
    get_first_ml_prediction_features <- function() {
      if(!exists("final_model_name") || !exists("feature_lists")) return(character())
      if(grepl("^Ens \\[", final_model_name)) {
        base_members <- get_locked_ensemble_members(final_model_name)
        return(unique(make.names(unlist(feature_lists[base_members]), unique = FALSE)))
      }
      unique(make.names(feature_lists[[final_model_name]], unique = FALSE))
    }
    
    prepare_locked_validation_data <- function(expr_mat, meta_df, required_features = NULL) {
      if(!"Sample" %in% colnames(meta_df)) {
        if("Sample_ID" %in% colnames(meta_df)) meta_df <- meta_df %>% dplyr::rename(Sample = Sample_ID)
        else meta_df <- meta_df %>% rownames_to_column("Sample")
      }
      
      meta_df$Sample <- gsub("\\.", "-", meta_df$Sample)
      colnames(expr_mat) <- gsub("\\.", "-", colnames(expr_mat))
      
      target_meta <- meta_df %>% filter(Group %in% c("Normal", "Recurrence"))
      samps <- intersect(target_meta$Sample, colnames(expr_mat))
      target_meta <- target_meta %>% filter(Sample %in% samps) %>% arrange(match(Sample, samps))
      samps <- target_meta$Sample
      
      if(length(samps) == 0) {
        return(list(data = data.frame(Group = factor(levels = c("Control", "Case"))),
                    meta = target_meta, samples = character(), available_features = character(),
                    missing_features = required_features))
      }
      
      expr_sub <- expr_mat[, samps, drop = FALSE]
      safe_gene_names <- make.names(rownames(expr_sub), unique = TRUE)
      rownames(expr_sub) <- safe_gene_names
      
      x <- as.data.frame(t(expr_sub), check.names = FALSE)
      colnames(x) <- safe_gene_names
      available_features <- colnames(x)
      
      missing_features <- character()
      if(!is.null(required_features) && length(required_features) > 0) {
        required_features <- unique(make.names(required_features, unique = FALSE))
        missing_features <- setdiff(required_features, available_features)
        if(length(missing_features) > 0) {
          for(mg in missing_features) x[[mg]] <- 0
        }
        x <- x[, required_features, drop = FALSE]
      }
      
      x$Group <- factor(target_meta$Group, levels = c("Normal", "Recurrence"),
                        labels = c("Control", "Case"))
      
      list(data = x, meta = target_meta, samples = samps,
           available_features = available_features, missing_features = missing_features)
    }
    
    predict_locked_first_ml <- function(prepped) {
      if(!exists("final_model_name") || !exists("top_model_objs") || !exists("feature_lists")) {
        return(list(score = rep(NA_real_, nrow(prepped$data)), used_models = character(), used_features = character()))
      }
      
      predict_one_model <- function(model_name) {
        fit_obj <- top_model_objs[[model_name]]
        model_features <- unique(make.names(feature_lists[[model_name]], unique = FALSE))
        model_features <- intersect(model_features, colnames(prepped$data))
        
        if(is.null(fit_obj) || length(model_features) < 2) return(NULL)
        
        new_dat <- prepped$data[, c(model_features, "Group"), drop = FALSE]
        tryCatch({
          as.numeric(predict(fit_obj, new_dat, type = "prob")[, "Case"])
        }, error = function(e) NULL)
      }
      
      if(grepl("^Ens \\[", final_model_name)) {
        base_members <- get_locked_ensemble_members(final_model_name)
        base_members <- base_members[base_members %in% names(top_model_objs)]
        
        pred_list <- list()
        used_features <- character()
        for(m in base_members) {
          p <- predict_one_model(m)
          if(!is.null(p) && length(p) == nrow(prepped$data)) {
            pred_list[[m]] <- p
            used_features <- unique(c(used_features, make.names(feature_lists[[m]], unique = FALSE)))
          }
        }
        
        if(length(pred_list) < 1) {
          return(list(score = rep(NA_real_, nrow(prepped$data)), used_models = character(), used_features = character()))
        }
        
        p_mat <- as.data.frame(pred_list, check.names = FALSE)
        if(grepl("SoftWeight", final_model_name)) {
          auc_weights <- sapply(colnames(p_mat), function(m) results_log$AUC[match(m, results_log$Model)])
          auc_weights[is.na(auc_weights) | auc_weights <= 0] <- 1
          auc_weights <- auc_weights / sum(auc_weights)
          score <- as.numeric(as.matrix(p_mat) %*% auc_weights)
        } else if(grepl("HardVote", final_model_name)) {
          score <- rowMeans(p_mat > 0.5, na.rm = TRUE)
        } else {
          score <- rowMeans(p_mat, na.rm = TRUE)
        }
        
        return(list(score = score, used_models = colnames(p_mat), used_features = unique(used_features)))
      }
      
      score <- predict_one_model(final_model_name)
      if(is.null(score)) score <- rep(NA_real_, nrow(prepped$data))
      list(score = score, used_models = final_model_name,
           used_features = unique(make.names(feature_lists[[final_model_name]], unique = FALSE)))
    }
    
    make_locked_bpwv_weights <- function(top_n = 20, direction = c("class", "prog")) {
      # [2ND-TIER 261026q] 잠금 가중 = 티어 리스트 전체 순위(Master_Rank) 상위 top_n · 동일 가중
      #   direction = "class": sign(logFC) — 그룹 분류 AUC · "prog": sign(β) — 예후 C-index (Paradox 유전자에서 둘이 반대)
      #   구: Final_Master_Score × sign(logFC) (하이브리드 점수 가중) — 가중 방식이 결과를 바꾸지 않아 (구 4.9 실측 ±0.002 · 감사 §5.1) 동일 가중으로 잠근다
      direction <- match.arg(direction)
      if(!exists("final_master_ranking") || is.null(final_master_ranking) || nrow(final_master_ranking) == 0) {
        return(numeric())
      }
      rank_df <- as.data.frame(final_master_ranking)
      if ("Master_Rank" %in% colnames(rank_df)) rank_df <- rank_df[order(rank_df$Master_Rank), , drop = FALSE]
      rank_df <- head(rank_df, min(top_n, nrow(rank_df)))
      for (.cn in c("logFC", "HR")) if (!.cn %in% colnames(rank_df)) rank_df[[.cn]] <- NA_real_
      v <- if (direction == "class") suppressWarnings(as.numeric(rank_df$logFC)) else log(suppressWarnings(as.numeric(rank_df$HR)))
      weights <- sign(v); weights[!is.finite(weights) | weights == 0] <- 1
      names(weights) <- make.names(rank_df$Gene, unique = FALSE)
      weights
    }

    score_locked_bpwv <- function(prepped, bpwv_weights) {
      if(length(bpwv_weights) < 2) return(rep(NA_real_, nrow(prepped$data)))
      common_genes <- intersect(names(bpwv_weights), colnames(prepped$data))
      if(length(common_genes) < 2) return(rep(NA_real_, nrow(prepped$data)))
      as.numeric(as.matrix(prepped$data[, common_genes, drop = FALSE]) %*% bpwv_weights[common_genes])
    }
    
    get_training_threshold <- function(obs, score) {
      keep <- complete.cases(obs, score)
      obs <- obs[keep]; score <- score[keep]
      if(length(score) < 5 || length(unique(obs)) < 2) return(NA_real_)
      
      roc_obj <- tryCatch(
        pROC::roc(response = obs, predictor = score, levels = c("Control", "Case"),
                  direction = "<", quiet = TRUE),
        error = function(e) NULL
      )
      if(is.null(roc_obj)) return(NA_real_)
      
      thr <- tryCatch({
        as.numeric(pROC::coords(roc_obj, x = "best", best.method = "youden",
                                ret = "threshold", transpose = FALSE)[1])
      }, error = function(e) NA_real_)
      if(is.na(thr) || is.infinite(thr)) thr <- median(score, na.rm = TRUE)
      thr
    }
    
    calc_locked_metrics <- function(obs, score, threshold) {
      keep <- complete.cases(obs, score)
      obs <- droplevels(obs[keep])
      score <- score[keep]
      
      empty_row <- data.frame(AUC = NA_real_, Accuracy = NA_real_, F1 = NA_real_,
                              Precision = NA_real_, Sensitivity = NA_real_,
                              Specificity = NA_real_, stringsAsFactors = FALSE)
      if(length(score) < 5 || length(unique(obs)) < 2) return(empty_row)
      
      roc_obj <- tryCatch(
        pROC::roc(response = obs, predictor = score, levels = c("Control", "Case"),
                  direction = "<", quiet = TRUE),
        error = function(e) NULL
      )
      auc_val <- if(is.null(roc_obj)) NA_real_ else as.numeric(pROC::auc(roc_obj))
      
      if(is.na(threshold) || is.infinite(threshold)) threshold <- median(score, na.rm = TRUE)
      pred_class <- factor(ifelse(score >= threshold, "Case", "Control"),
                           levels = c("Control", "Case"))
      
      cm <- tryCatch(caret::confusionMatrix(pred_class, obs, positive = "Case"),
                     error = function(e) NULL)
      if(is.null(cm)) return(empty_row %>% mutate(AUC = auc_val))
      
      data.frame(
        AUC = auc_val,
        Accuracy = as_metric(cm$overall["Accuracy"]),
        F1 = as_metric(cm$byClass["F1"]),
        Precision = as_metric(cm$byClass["Pos Pred Value"]),
        Sensitivity = as_metric(cm$byClass["Sensitivity"]),
        Specificity = as_metric(cm$byClass["Specificity"]),
        stringsAsFactors = FALSE
      )
    }
    
    calc_locked_marker_table <- function(cohort_id, prepped, first_features, bpwv_weights) {
      marker_genes <- unique(c(first_features, names(bpwv_weights)))
      marker_genes <- marker_genes[!is.na(marker_genes) & marker_genes != ""]
      if(length(marker_genes) == 0) return(data.frame())
      
      master_ref <- data.frame()
      if(exists("final_master_ranking") && !is.null(final_master_ranking) &&
         "Gene" %in% colnames(final_master_ranking)) {
        master_ref <- final_master_ranking %>%
          mutate(
            Safe_Gene = make.names(Gene, unique = FALSE),
            TRAIN_logFC = if("logFC" %in% colnames(.)) suppressWarnings(as.numeric(logFC)) else NA_real_,
            BPWV_Master_Rank = row_number(),
            BPWV_Final_Master_Score = if("Final_Master_Score" %in% colnames(.)) suppressWarnings(as.numeric(Final_Master_Score)) else NA_real_
          ) %>%
          dplyr::select(Safe_Gene, Original_Gene = Gene, TRAIN_logFC, BPWV_Master_Rank, BPWV_Final_Master_Score)
      }
      
      obs <- prepped$data$Group
      out_list <- lapply(marker_genes, function(g) {
        available <- g %in% prepped$available_features
        vals <- if(g %in% colnames(prepped$data)) suppressWarnings(as.numeric(prepped$data[[g]])) else rep(NA_real_, nrow(prepped$data))
        if(!available) vals[] <- NA_real_
        
        ref_idx <- if(nrow(master_ref) > 0) match(g, master_ref$Safe_Gene) else NA_integer_
        original_gene <- if(!is.na(ref_idx)) master_ref$Original_Gene[ref_idx] else g
        train_logfc <- if(!is.na(ref_idx)) master_ref$TRAIN_logFC[ref_idx] else NA_real_
        bpwv_rank <- if(!is.na(ref_idx)) master_ref$BPWV_Master_Rank[ref_idx] else NA_integer_
        bpwv_score <- if(!is.na(ref_idx)) master_ref$BPWV_Final_Master_Score[ref_idx] else NA_real_
        
        control_mean <- if(any(obs == "Control", na.rm = TRUE)) mean(vals[obs == "Control"], na.rm = TRUE) else NA_real_
        case_mean <- if(any(obs == "Case", na.rm = TRUE)) mean(vals[obs == "Case"], na.rm = TRUE) else NA_real_
        cohort_delta <- case_mean - control_mean
        
        direction_concordant <- NA
        if(!is.na(train_logfc) && !is.na(cohort_delta) && abs(train_logfc) > 0 && abs(cohort_delta) > 0) {
          direction_concordant <- sign(train_logfc) == sign(cohort_delta)
        }
        
        auc_case_high <- NA_real_
        auc_oriented <- NA_real_
        keep <- complete.cases(obs, vals)
        if(sum(keep) >= 5 && length(unique(obs[keep])) >= 2 && sd(vals[keep], na.rm = TRUE) > 1e-9) {
          auc_case_high <- tryCatch({
            as.numeric(pROC::auc(pROC::roc(response = obs[keep], predictor = vals[keep],
                                           levels = c("Control", "Case"),
                                           direction = "<", quiet = TRUE)))
          }, error = function(e) NA_real_)
          auc_oriented <- auc_case_high
          if(!is.na(train_logfc) && train_logfc < 0 && !is.na(auc_case_high)) {
            auc_oriented <- 1 - auc_case_high
          }
        }
        
        data.frame(
          Cohort = cohort_id,
          Marker = g,
          Original_Gene = original_gene,
          In_1st_ML_Locked_Formula = g %in% first_features,
          In_2nd_BPWV_Locked_Formula = g %in% names(bpwv_weights),
          Available_In_Cohort = available,
          Used_In_Cohort_Score = available && (g %in% first_features || g %in% names(bpwv_weights)),
          BPWV_Master_Rank = bpwv_rank,
          BPWV_Final_Master_Score = bpwv_score,
          BPWV_Locked_Weight = if(g %in% names(bpwv_weights)) as.numeric(bpwv_weights[g]) else NA_real_,
          TRAIN_logFC = train_logfc,
          Cohort_Mean_Control = control_mean,
          Cohort_Mean_Case = case_mean,
          Cohort_Delta_CaseMinusControl = cohort_delta,
          Direction_Concordant_With_TRAIN = direction_concordant,
          Univariate_AUC_CaseHigh = auc_case_high,
          Univariate_AUC_Oriented_By_TRAIN = auc_oriented,
          stringsAsFactors = FALSE
        )
      })
      
      bind_rows(out_list)
    }
    
    # ==============================================================================
    # 💡 [M4 Patch] Framework Projection: Unlocking Gene Pool for Dynamic Re-ranking
    # (수식과 가중치는 TRAIN에 락을 걸되, 투영되는 유전자 입구 컷은 전면 해제)
    # ==============================================================================
    get_geo_formula_candidate_genes <- function(available_features) {
      message("\n-> [Framework Logic] Unlocking Gene Pool for Secondary ML Projection...")
      
      # 🟢 [수정 완료] 1순위: 초기 DEG 필터를 통과한 전체 ML 풀(수천 개) 우선 개방 (진정한 족쇄 해제!)
      if(exists("final_ml_pool_safe") && length(final_ml_pool_safe) > 0) {
        candidate_genes <- make.names(final_ml_pool_safe, unique = FALSE)
        message(sprintf("   -> Unlocked with full DEG pool: %d genes", length(candidate_genes)))
        
        # 2순위 (폴백): 전체 풀이 없다면, 1차 ML 앙상블 통과 풀로 개방
      } else if(exists("locked_first_features") && length(locked_first_features) > 0) {
        candidate_genes <- locked_first_features
        message("   -> Warning: Using locked_first_features as fallback.")
        
        # 3순위 (폴백): 1, 2순위 모두 없을 경우 에러 방지를 위해 전체 유전자 개방
      } else {
        candidate_genes <- available_features
      }
      
      # 데이터 무결성 검증 (NA 및 공백 제거)
      candidate_genes <- unique(candidate_genes[!is.na(candidate_genes) & candidate_genes != ""])
      
      # 충돌 방어: 현재 GEO 코호트 플랫폼에 존재하는 유전자와 교집합만 추출
      candidate_genes <- intersect(candidate_genes, available_features)
      
      # 안전장치: 플랫폼 불일치로 남은 유전자가 2개 미만일 경우 전체 개방
      if(length(candidate_genes) < 2) {
        message("!! Warning: Unlocked pool too small due to platform mismatch. Falling back to available features.")
        candidate_genes <- available_features
      }
      
      return(unique(candidate_genes))
    }
    
    rank01 <- function(x) {
      x <- suppressWarnings(as.numeric(x))
      x[is.na(x) | is.infinite(x)] <- 0
      if(length(x) <= 1 || sd(x, na.rm = TRUE) < 1e-9) return(rep(0.5, length(x)))
      r <- rank(x, ties.method = "average", na.last = "keep")
      (r - 1) / (sum(!is.na(x)) - 1)
    }
    
    # ==============================================================================
    # 🌟 [Fix] calc_geo_fixed_formula_marker_ranking (Cox-Wide & pmin Patch)
    # ==============================================================================
    calc_geo_fixed_formula_marker_ranking <- function(cohort_id, prepped_rank, formula_weights) {
      candidate_genes <- setdiff(colnames(prepped_rank$data), "Group")
      if(length(candidate_genes) < 2 || length(formula_weights) == 0) return(data.frame())
      
      obs <- prepped_rank$data$Group
      mat <- t(as.matrix(prepped_rank$data[, candidate_genes, drop = FALSE]))
      rownames(mat) <- candidate_genes
      mat[is.na(mat) | is.infinite(mat)] <- 0
      
      control_idx <- which(obs == "Control")
      case_idx <- which(obs == "Case")
      if(length(control_idx) < 2 || length(case_idx) < 2) return(data.frame())
      
      mean_control <- rowMeans(mat[, control_idx, drop = FALSE], na.rm = TRUE)
      mean_case <- rowMeans(mat[, case_idx, drop = FALSE], na.rm = TRUE)
      delta_case_minus_control <- mean_case - mean_control
      abs_delta <- abs(delta_case_minus_control)
      
      t_stat <- sapply(candidate_genes, function(g) {
        tryCatch({ abs(as.numeric(t.test(mat[g, case_idx], mat[g, control_idx])$statistic)) }, error = function(e) 0)
      })
      
      inv_case_sd <- 1 / (apply(mat[, case_idx, drop = FALSE], 1, sd, na.rm = TRUE) + 1e-5)
      stability_score <- 1 / (1 + (apply(mat, 1, sd, na.rm = TRUE) / (abs(rowMeans(mat, na.rm = TRUE)) + 1e-5)))
      vote_score <- if(exists("feature_lists")) {
        sapply(candidate_genes, function(g) sum(sapply(feature_lists, function(x) g %in% make.names(x, unique = FALSE))))
      } else { rep(0, length(candidate_genes)) }
      
      deg_ref <- data.frame()
      if(exists("deg_res") && "Gene" %in% colnames(deg_res)) {
        deg_ref <- deg_res %>%
          mutate(Safe_Gene = make.names(Gene, unique = FALSE),
                 TRAIN_logFC_ref = if("logFC" %in% colnames(.)) suppressWarnings(as.numeric(logFC)) else NA_real_,
                 TRAIN_adjP_ref = if("adj.P.Val" %in% colnames(.)) suppressWarnings(as.numeric(adj.P.Val)) else NA_real_)
      }
      
      train_logfc <- rep(NA_real_, length(candidate_genes)); names(train_logfc) <- candidate_genes
      train_adjp <- rep(NA_real_, length(candidate_genes)); names(train_adjp) <- candidate_genes
      if(nrow(deg_ref) > 0) {
        m <- match(candidate_genes, deg_ref$Safe_Gene)
        train_logfc[!is.na(m)] <- deg_ref$TRAIN_logFC_ref[m[!is.na(m)]]
        train_adjp[!is.na(m)] <- deg_ref$TRAIN_adjP_ref[m[!is.na(m)]]
      }
      
      ml_imp <- rep(0, length(candidate_genes)); names(ml_imp) <- candidate_genes
      if(exists("ml_imp_df") && all(c("Gene", "Overall") %in% colnames(ml_imp_df))) {
        imp_ref <- ml_imp_df %>% mutate(Safe_Gene = make.names(Gene, unique = FALSE))
        m <- match(candidate_genes, imp_ref$Safe_Gene)
        ml_imp[!is.na(m)] <- suppressWarnings(as.numeric(imp_ref$Overall[m[!is.na(m)]]))
      }
      
      # [Cox-Wide 패치] 연료 주입
      train_hr <- rep(1, length(candidate_genes)); names(train_hr) <- candidate_genes
      train_cox_p <- rep(1, length(candidate_genes)); names(train_cox_p) <- candidate_genes
      if (exists("surv_check_full")) {
        m_cox <- match(candidate_genes, make.names(surv_check_full$Gene, unique=FALSE))
        train_hr[!is.na(m_cox)] <- surv_check_full$HR[m_cox[!is.na(m_cox)]]
        train_cox_p[!is.na(m_cox)] <- surv_check_full$P_Value[m_cox[!is.na(m_cox)]]
      } else if (exists("surv_check_df")) {
        m_cox <- match(candidate_genes, make.names(surv_check_df$Gene, unique=FALSE))
        train_hr[!is.na(m_cox)] <- surv_check_df$HR[m_cox[!is.na(m_cox)]]
        train_cox_p[!is.na(m_cox)] <- surv_check_df$P_Value[m_cox[!is.na(m_cox)]]
      }
      
      # ==============================================================================
      # [P-11b] Locked 투사 — 학습 시점 점수 조회 방식
      #
      # 기존 방식은 각 수식을 외부 코호트에서 재구성했으나,
      #   ① BPWV-R 수식은 전부 3-way (eN, eP, eR) 함수이고
      #      외부 코호트는 Control/Case 2-way라 d2 계산이 불가능하다.
      #   ② 재구성 로직이 학습부와 별도 관리되어 정의가 어긋나는 사고가
      #      실제로 발생했다 (F11/F15/F16).
      #
      # 학습 시점 점수를 그대로 조회한다. 이것이 locked model의 정의다.
      # ==============================================================================
      
      .train_scores <- NULL
      if (exists("bpwv_train_scores")) {
        .train_scores <- bpwv_train_scores
      } else {
        .p <- file.path(deliverables_dir, "03b_BPWV_train_scores.rds")
        if (file.exists(.p)) .train_scores <- readRDS(.p)
      }
      
      if (is.null(.train_scores)) {
        stop(paste0(
          "[FATAL] BPWV 학습 점수(03b_BPWV_train_scores.rds)를 찾을 수 없습니다.\n",
          "  locked 투사는 학습 시점 수식 점수를 필요로 합니다.\n",
          "  P-11a 패치가 적용된 상태로 학습부를 먼저 실행하십시오."
        ))
      }
      
      formula_component <- function(fname) {
        v_train <- .train_scores[[fname]]
        if (is.null(v_train)) {
          message(sprintf("   ⚠️ [LOCK] '%s' 학습 점수 없음. 중립값(0.5) 처리", fname))
          return(rep(0.5, length(candidate_genes)))
        }
        out <- v_train[candidate_genes]
        out[is.na(out)] <- 0.5   # 외부 플랫폼에 있으나 학습 패널에 없던 유전자
        stats::setNames(as.numeric(out), candidate_genes)
      }
      
      # 투사 무결성 로그 — 90% 미만이면 make.names 불일치 의심
      .n_cov <- sum(candidate_genes %in% names(.train_scores[[1]]))
      message(sprintf("   -> [LOCK] %s: %d/%d genes covered by TRAIN scores (%.1f%%)",
                      cohort_id, .n_cov, length(candidate_genes),
                      100 * .n_cov / max(1, length(candidate_genes))))
      
      component_list <- list()
      applicable_weights <- numeric()
      for(fname in names(formula_weights)) {
        comp_raw <- formula_component(fname)
        comp_norm <- rank01(comp_raw)
        if(length(comp_norm) == length(candidate_genes) && sd(comp_norm, na.rm = TRUE) > 1e-9) {
          component_list[[fname]] <- comp_norm
          w <- suppressWarnings(as.numeric(formula_weights[fname]))
          if(length(w) == 0 || is.na(w) || is.infinite(w)) w <- 0
          applicable_weights[fname] <- w
        }
      }
      
      if(length(component_list) == 0 || sum(abs(applicable_weights), na.rm = TRUE) < 1e-9) {
        component_list <- list(GEO_TSPS_Fallback = rank01(t_stat))
        applicable_weights <- c(GEO_TSPS_Fallback = 1)
      }
      
      comp_mat <- as.matrix(as.data.frame(component_list, check.names = FALSE))
      geo_formula_score <- as.numeric(comp_mat %*% applicable_weights[colnames(comp_mat)])
      
      # (이하 ranking_df 작성 로직은 동일)
      train_rank_ref <- data.frame()
      if(exists("final_master_ranking") && "Gene" %in% colnames(final_master_ranking)) {
        train_rank_ref <- final_master_ranking %>%
          mutate(Safe_Gene = make.names(Gene, unique = FALSE),
                 TRAIN_Master_Rank = row_number(),
                 In_TRAIN_Top20 = TRAIN_Master_Rank <= 20) %>%
          dplyr::select(Safe_Gene, TRAIN_Master_Rank, In_TRAIN_Top20)
      }
      
      auc_case_high <- sapply(candidate_genes, function(g) {
        vals <- mat[g, ]
        keep <- complete.cases(obs, vals)
        # [FIX] 부등호 반전 수정: 분산이 너무 작을 때(< 1e-9) NA를 반환하도록 교정
        if(sum(keep) < 5 || length(unique(obs[keep])) < 2 || sd(vals[keep], na.rm = TRUE) < 1e-9) return(NA_real_)
        tryCatch({ as.numeric(pROC::auc(pROC::roc(response = obs[keep], predictor = vals[keep], levels = c("Control", "Case"), direction = "<", quiet = TRUE))) }, error = function(e) NA_real_)
      })
      
      auc_oriented <- auc_case_high
      flip_idx <- !is.na(train_logfc) & train_logfc < 0 & !is.na(auc_oriented)
      auc_oriented[flip_idx] <- 1 - auc_oriented[flip_idx]
      
      ranking_df <- data.frame(
        Cohort = cohort_id, Marker = candidate_genes,
        GEO_Formula_Score = geo_formula_score,
        GEO_Formula_Components_Used = paste(colnames(comp_mat), collapse = ", "),
        Applicable_Formula_Weight_Sum = sum(abs(applicable_weights), na.rm = TRUE),
        TRAIN_logFC = as.numeric(train_logfc[candidate_genes]),
        Cohort_Mean_Control = mean_control[candidate_genes],
        Cohort_Mean_Case = mean_case[candidate_genes],
        Cohort_Delta_CaseMinusControl = delta_case_minus_control[candidate_genes],
        Direction_Concordant_With_TRAIN = ifelse(!is.na(train_logfc[candidate_genes]) & abs(train_logfc[candidate_genes]) > 0 & abs(delta_case_minus_control[candidate_genes]) > 0, sign(train_logfc[candidate_genes]) == sign(delta_case_minus_control[candidate_genes]), NA),
        Univariate_AUC_CaseHigh = auc_case_high[candidate_genes],
        Univariate_AUC_Oriented_By_TRAIN = auc_oriented[candidate_genes],
        stringsAsFactors = FALSE
      ) %>%
        arrange(desc(GEO_Formula_Score)) %>% mutate(GEO_Formula_Rank = row_number()) %>% relocate(GEO_Formula_Rank, .after = Cohort)
      
      if(nrow(train_rank_ref) > 0) {
        ranking_df <- ranking_df %>% left_join(train_rank_ref, by = c("Marker" = "Safe_Gene")) %>% mutate(In_TRAIN_Top20 = ifelse(is.na(In_TRAIN_Top20), FALSE, In_TRAIN_Top20))
      } else { ranking_df$TRAIN_Master_Rank <- NA_integer_; ranking_df$In_TRAIN_Top20 <- FALSE }
      
      ranking_df
    }
    
    calc_geo_marker_overlap <- function(ranking_df) {
      if(nrow(ranking_df) == 0 || !"TRAIN_Master_Rank" %in% colnames(ranking_df)) return(data.frame())
      train_top <- ranking_df %>% filter(!is.na(TRAIN_Master_Rank)) %>% arrange(TRAIN_Master_Rank)
      if(nrow(train_top) == 0) return(data.frame())
      
      bind_rows(lapply(c(5, 10, 20, 50), function(n) {
        geo_top <- head(ranking_df$Marker, n)
        train_n <- head(train_top$Marker, min(n, nrow(train_top)))
        overlap <- intersect(geo_top, train_n)
        data.frame(
          Cohort = ranking_df$Cohort[1],
          Top_N = n,
          GEO_Top_N_Count = length(geo_top),
          TRAIN_Top_N_Count = length(train_n),
          Overlap_Count = length(overlap),
          Jaccard = ifelse(length(union(geo_top, train_n)) > 0,
                           length(overlap) / length(union(geo_top, train_n)),
                           NA_real_),
          Overlap_Markers = paste(overlap, collapse = ", "),
          stringsAsFactors = FALSE
        )
      }))
    }
    
    extract_geo_selected_markers <- function(ranking_df, top_n = 20) {
      if(nrow(ranking_df) == 0) return(data.frame())
      
      ranking_df %>%
        group_by(Cohort) %>%
        arrange(GEO_Formula_Rank, .by_group = TRUE) %>%
        slice_head(n = top_n) %>%
        ungroup() %>%
        mutate(
          Test_Selected_Marker_Order = GEO_Formula_Rank,
          Selection_Source = "TEST/GEO fixed-formula scoring"
        ) %>%
        dplyr::select(
          Cohort,
          Test_Selected_Marker_Order,
          Marker,
          GEO_Formula_Score,
          TRAIN_Master_Rank,
          In_TRAIN_Top20,
          TRAIN_logFC,
          Cohort_Delta_CaseMinusControl,
          Direction_Concordant_With_TRAIN,
          Univariate_AUC_Oriented_By_TRAIN,
          Selection_Source,
          everything()
        )
    }
    
    # ══════════════════════════════════════════════════════════════════════
    # [FIX-A1] 검증 코호트는 파일 패턴이 아니라 COHORT_PLAN 에서 결정한다
    #   구: "^Combined_Expr_GSE" 패턴 → Combined_Expr_CPTAC3.rds(test1) 누락
    # [FIX-A2] TRAIN 코호트가 섞이면 중단, 이번 실행 이전 파일은 제외
    #   구: 이전 실행이 남긴 GSE121720(TRAIN 소속) 파일이 외부검증으로 보고됨
    # ══════════════════════════════════════════════════════════════════════
    .cohort_file_id <- function(x) toupper(sub("^geo", "GSE", x))
    .cohort_role <- function(id) {
      if (!exists("COHORT_PLAN")) return(NA_character_)
      for (r in c("holdout", "external1", "observe"))   # [PLAN-UNI]
        if (id %in% .cohort_file_id(COHORT_PLAN[[r]])) return(r)
      if (exists("EXTERNAL_COHORTS") && id %in% names(EXTERNAL_COHORTS)) return("external1")   # [PLAN-UNI] 통합형: GSE255626 = P_only
      if (id == "TRAIN") return("train")
      NA_character_
    }
    # [EVAL-AXIS] 코호트의 검증 축 — COHORT_PLAN$external1_axis 조회 (파일 ID ↔ 코호트 ID 양쪽)
    .cohort_axis <- function(id) {
      if (identical(id, "TRAIN")) return("TRAIN")
      ax <- COHORT_PLAN$external1_axis
      hit <- intersect(c(id, tolower(sub("^GSE", "geo", id))), names(ax))
      if (length(hit)) unname(ax[hit[1]]) else "UNSPECIFIED"
    }
    .cohort_evidence <- function(id) {
      if (identical(id, "TRAIN")) return("TRAIN_resubstitution")
      if (tolower(sub("^GSE", "geo", id)) %in% "geo263588") return("LIMITED — Primary 가 세포주 (조직 vs 세포주)")
      "CONFIRMATORY"
    }
    collect_geo_cohorts <- function() {
      if (!exists("COHORT_PLAN")) stop("[FIX-A1] COHORT_PLAN 없음 — Part 1 부터 실행할 것")
      .train_ids <- .cohort_file_id(COHORT_PLAN$train)
      .cand <- .cohort_file_id(c(COHORT_PLAN$holdout, COHORT_PLAN$external1, COHORT_PLAN$observe))   # [PLAN-UNI]
      if (exists("EXTERNAL_COHORTS")) .cand <- c(.cand, names(EXTERNAL_COHORTS))
      .cand <- unique(.cand)
      if (length(intersect(.cand, .train_ids)))
        stop("[FIX-A2] TRAIN 코호트가 검증 후보에 포함됨: ",
             paste(intersect(.cand, .train_ids), collapse = ", "))
      .ok <- character()
      for (id in .cand) {
        fe <- file.path(data_dir, paste0("Combined_Expr_", id, ".rds"))
        fm <- file.path(data_dir, paste0("Combined_Meta_", id, ".rds"))
        if (!file.exists(fe) || !file.exists(fm)) {
          message(sprintf("   ⚠️ [FIX-A1] %s: 파일 없음 — 검증 제외", id)); next
        }
        if (exists("RUN_START_TIME") && min(file.mtime(c(fe, fm))) < RUN_START_TIME) {
          message(sprintf("   ⚠️ [FIX-A2] %s: 이번 실행 이전 파일(잔존) — 검증 제외", id)); next
        }
        .ok <- c(.ok, id)
      }
      .all <- sub("^Combined_Expr_(.*)\\.rds$", "\\1",
                  list.files(data_dir, pattern = "^Combined_Expr_.*\\.rds$"))
      .ignored <- setdiff(.all, c(.ok, "TRAIN", "INTERNAL", "EXTERNAL", "3WAY_FULL"))
      if (length(.ignored))
        message(sprintf("   ℹ️ [FIX-A2] 검증에 쓰지 않는 파일: %s", paste(.ignored, collapse = ", ")))
      message(sprintf("   [FIX-A1] 검증 코호트: %s",
                      paste(sprintf("%s(%s)", .ok, vapply(.ok, .cohort_role, "")), collapse = ", ")))
      .ok
    }
    
    locked_first_features <- get_first_ml_prediction_features()
    locked_bpwv_weights <- make_locked_bpwv_weights(top_n = 20)
    # [2ND-TIER 261026q] 예후 방향 잠금 가중 (sign β · C-index 용) — 분류 점수(locked_bpwv_weights = sign logFC)와 같은 유전자 · 구 동일 가중 비교는 2차 가중 = 동일 가중이라 삭제
    locked_prog_weights <- make_locked_bpwv_weights(top_n = 20, direction = "prog")
    locked_required_features <- unique(c(locked_first_features, names(locked_bpwv_weights)))
    
    train_prepped <- prepare_locked_validation_data(expr_scaled, meta, locked_required_features)
    train_first <- predict_locked_first_ml(train_prepped)
    train_bpwv_score <- score_locked_bpwv(train_prepped, locked_bpwv_weights)
    
    threshold_1st <- get_training_threshold(train_prepped$data$Group, train_first$score)
    threshold_bpwv <- get_training_threshold(train_prepped$data$Group, train_bpwv_score)
    
    cohort_ids <- c("TRAIN", collect_geo_cohorts())
    locked_validation_results <- data.frame()
    locked_prediction_log <- data.frame()
    locked_db_only <- data.frame()            # [EVAL-AXIS]
    locked_scaling_ablation <- data.frame()   # [EXT-NORM S5-b]
    locked_missing_log <- data.frame()
    locked_marker_validation_log <- data.frame()
    locked_geo_formula_marker_ranking <- data.frame()
    locked_geo_formula_marker_overlap <- data.frame()
    
    # 🌟 [패치 2-A] GEO 투영 전, 개방될 전체 유전자 풀의 TRAIN Cox 성적표 일괄 계산
    message("-> [Pre-computation] Calculating TRAIN Cox parameters for the entire unlocked pool...")
    surv_check_full_list <- list()
    pri_surv_train <- meta %>% filter(Group == "Recurrence", !is.na(OS_Time), as.numeric(OS_Time) > 0, !is.na(OS_Status)) %>%
      mutate(OS_Time = as.numeric(as.character(OS_Time)), OS_Status = as.numeric(as.character(OS_Status)))
    
    if(exists("final_ml_pool_safe")) {
      for(g in final_ml_pool_safe) {
        try({
          .g_sym <- if (g %in% names(ML_SAFE2ORIG)) ML_SAFE2ORIG[[g]] else g   # [FIX-GK-NAMEMAP 261017f] 안전 이름 → 원래 심볼 (expr 행 이름) · 구: 하이픈 유전자 Cox 가 조용히 실패
          sdf <- pri_surv_train %>% mutate(Expr = as.numeric(expr[.g_sym, Sample]))
          fit_cox <- coxph(Surv(OS_Time, OS_Status) ~ Expr, data=sdf)
          s_cox <- summary(fit_cox)
          surv_check_full_list[[g]] <- data.frame(Gene=.g_sym, HR=s_cox$coefficients[1, 2], P_Value=s_cox$coefficients[1, 5])   # [FIX-GK-NAMEMAP] 원래 심볼로 기록 (GEO 투사는 make.names 로 · ARR 참조는 원래 심볼로 맞춘다)
        }, silent=TRUE)
      }
      surv_check_full <- bind_rows(surv_check_full_list)
      message(sprintf("   ✅ Cox fuel generated for %d unlocked genes.", nrow(surv_check_full)))
    }
    
    for(cohort_id in cohort_ids) {
    # [EVAL-AXIS] 트랙 대비가 없는 코호트는 평가하지 않는다 — DB 편입만
    if (cohort_id != "TRAIN" && !(.cohort_axis(cohort_id) %in% COHORT_PLAN$eval_axis)) {
      locked_db_only <- rbind(locked_db_only, data.frame(
        Cohort = cohort_id, Axis = .cohort_axis(cohort_id), Role = .cohort_role(cohort_id),
        Reason = sprintf("트랙 %s 는 축 %s 만 평가 — 이 코호트는 DB 편입만",
                         COHORT_PLAN$track, paste(COHORT_PLAN$eval_axis, collapse = "/")),
        stringsAsFactors = FALSE))
      message(sprintf("   -> [%s] DB_only (축 %s ≠ 평가축 %s)", cohort_id, .cohort_axis(cohort_id),
                      paste(COHORT_PLAN$eval_axis, collapse = "/")))
      next
    }
      if(cohort_id == "TRAIN") {
        e_mat <- expr_scaled
        m_df <- meta
        prepped <- train_prepped
        first_score <- train_first$score
        bpwv_score <- train_bpwv_score
      } else {
        expr_path <- file.path(data_dir, paste0("Combined_Expr_", cohort_id, ".rds"))
        meta_path <- file.path(data_dir, paste0("Combined_Meta_", cohort_id, ".rds"))
        if(!file.exists(expr_path) || !file.exists(meta_path)) next
        
        e_mat <- readRDS(expr_path)
        m_df <- readRDS(meta_path)
        prepped <- prepare_locked_validation_data(e_mat, m_df, locked_required_features)
        first_score <- predict_locked_first_ml(prepped)$score
        bpwv_score <- score_locked_bpwv(prepped, locked_bpwv_weights)
      }
      
      # [2ND-TIER 261026q] 예후 C-index 는 예후 방향(sign β) 점수로 — 분류 점수(bpwv_score, sign logFC)는 Paradox 유전자에서 방향이 반대
      prog_score <- score_locked_bpwv(prepped, locked_prog_weights)
      .cb <- if (exists(".bpwv_cindex")) .bpwv_cindex(m_df, prepped$samples, prog_score) else c(C = NA_real_, Events = 0, N = 0)
      
      locked_marker_validation_log <- rbind(
        locked_marker_validation_log,
        calc_locked_marker_table(cohort_id, prepped, locked_first_features, locked_bpwv_weights)
      )
      
      # [2ND-TIER 261026q] GEO 수식 재순위(calc_geo_fixed_formula_marker_ranking)는 2차 수식 가중치가 있어야 성립한다 — 티어 리스트에는 가중치가 없어 생략 (시트에는 사유를 적는다)
      
      if(nrow(prepped$data) < 5 || length(unique(na.omit(prepped$data$Group))) < 2) {
        message(sprintf("   -> [%s] skipped: insufficient Normal/Recurrence class diversity.", cohort_id))
        next
      }
      
      metrics_1st <- calc_locked_metrics(prepped$data$Group, first_score, threshold_1st)
      metrics_bpwv <- calc_locked_metrics(prepped$data$Group, bpwv_score, threshold_bpwv)
      # [EVAL-UNIT] 평가 단위 집계 — 다구역·반복 채취 코호트는 샘플 AUC 가 부풀려진다
      #   TumorID 가 있으면 종양 단위, 없고 PatientID 가 중복되면 (환자 × 군) 단위로 점수 평균.
      #   주분석 = 집계 단위, 샘플 단위는 민감도.
      .unit_label <- "sample"; .auc1_unit <- NA_real_; .aucb_unit <- NA_real_; .n_unit <- NA_integer_
      if (cohort_id != "TRAIN") {
        .mm <- prepped$meta
        .key <- if ("TumorID" %in% names(.mm) && any(!is.na(.mm$TumorID))) paste(.mm$TumorID, .mm$Group) else
          if ("PatientID" %in% names(.mm) && any(!is.na(.mm$PatientID))) paste(.mm$PatientID, .mm$Group) else NULL
        if (!is.null(.key) && anyDuplicated(.key)) {
          .lab_u <- tapply(as.character(prepped$data$Group), .key, function(x) x[1])
          .lab_u <- factor(.lab_u, levels = c("Control", "Case"))
          .auc1_unit <- calc_locked_metrics(.lab_u, as.numeric(tapply(first_score, .key, mean, na.rm = TRUE)), threshold_1st)$AUC
          .aucb_unit <- calc_locked_metrics(.lab_u, as.numeric(tapply(bpwv_score,  .key, mean, na.rm = TRUE)), threshold_bpwv)$AUC
          .n_unit <- length(.lab_u)
          .unit_label <- if ("TumorID" %in% names(.mm) && any(!is.na(.mm$TumorID))) "tumor" else "patient×group"
        }
      }

      # [EXT-NORM S5-b · W1] 스케일링 3종 — 통합형 S5-b 이식 (1차 ML · 2차 BPWV 위험점수 공통)
      #   indep_z  : 외부 자기 평균/SD   → 구성비 의존 O · 플랫폼 오프셋 면역   ★주분석 (통합형과 동일)★
      #   frozen_z : 학습 평균/SD 동결   → 구성비 의존 X · 플랫폼 오프셋 노출   (W1 원칙: 훈련→테스트 단방향)
      #   hybrid_z : 외부 중앙값 + 학습 SD → SD 팽창만 교정
      #   세 가지 모두 보고한다. 임계값 지표는 frozen_z 에서만 이론적으로 전이 가능하다.
      if (cohort_id != "TRAIN") {
        locked_scaling_ablation <- rbind(locked_scaling_ablation, data.frame(
          Cohort = cohort_id, Scaling = "indep_z", Primary_Analysis = TRUE,
          AUC_1st = metrics_1st$AUC, Sens_1st = metrics_1st$Sensitivity, Spec_1st = metrics_1st$Specificity,
          AUC_BPWV = metrics_bpwv$AUC, Sens_BPWV = metrics_bpwv$Sensitivity, Spec_BPWV = metrics_bpwv$Specificity,
          stringsAsFactors = FALSE))
        .rawp <- file.path(data_dir, paste0("Combined_ExprRAW_", cohort_id, ".rds"))
        if (exists("FROZEN_SCALER") && file.exists(.rawp)) {
          .raw <- readRDS(.rawp)
          .g   <- intersect(rownames(.raw), FROZEN_SCALER$genes)
          .sub <- .raw[.g, , drop = FALSE]
          .alt <- list(
            frozen_z = sweep(sweep(.sub, 1, FROZEN_SCALER$mu[.g], "-"), 1, FROZEN_SCALER$sd[.g], "/"),
            hybrid_z = sweep(sweep(.sub, 1, apply(.sub, 1, median, na.rm = TRUE), "-"), 1, FROZEN_SCALER$sd[.g], "/"))
          for (.nm in names(.alt)) {
            .mat <- .alt[[.nm]]; .mat[!is.finite(.mat)] <- 0
            .pp  <- prepare_locked_validation_data(.mat, m_df, locked_required_features)
            if (nrow(.pp$data) < 5 || length(unique(na.omit(.pp$data$Group))) < 2) next
            .m1 <- calc_locked_metrics(.pp$data$Group, predict_locked_first_ml(.pp)$score, threshold_1st)
            .mb <- calc_locked_metrics(.pp$data$Group, score_locked_bpwv(.pp, locked_bpwv_weights), threshold_bpwv)
            locked_scaling_ablation <- rbind(locked_scaling_ablation, data.frame(
              Cohort = cohort_id, Scaling = .nm, Primary_Analysis = FALSE,
              AUC_1st = .m1$AUC, Sens_1st = .m1$Sensitivity, Spec_1st = .m1$Specificity,
              AUC_BPWV = .mb$AUC, Sens_BPWV = .mb$Sensitivity, Spec_BPWV = .mb$Specificity,
              stringsAsFactors = FALSE))
          }
          message(sprintf("   -> [%s] S5-b 스케일링 3종: %s", cohort_id,
                          paste(sprintf("%s AUC=%.3f", locked_scaling_ablation$Scaling[locked_scaling_ablation$Cohort == cohort_id],
                                        locked_scaling_ablation$AUC_1st[locked_scaling_ablation$Cohort == cohort_id]), collapse = " | ")))
        } else message(sprintf("   ⚠️ [S5-b] %s: raw 파일 또는 스케일러 부재 → indep_z 만 평가", cohort_id))
      }
      # [FIX-A3] 고정 임계값이 한 클래스로 몰리면 경고 (AUC 는 순위 기반이라 영향 없음)
      if (cohort_id != "TRAIN" && (isTRUE(metrics_1st$Sensitivity == 0) || isTRUE(metrics_1st$Specificity == 0)))
        message(sprintf("   ⚠️ [FIX-A3] %s: TRAIN 임계값 붕괴 (Sens=%.2f, Spec=%.2f) — 임계값 지표 보고 불가",
                        cohort_id, metrics_1st$Sensitivity, metrics_1st$Specificity))
      
      locked_validation_results <- rbind(
        locked_validation_results,
        data.frame(
          Cohort = cohort_id,
          Samples = nrow(prepped$data),
          Normal_N = sum(prepped$data$Group == "Control", na.rm = TRUE),
          Primary_N = sum(prepped$data$Group == "Case", na.rm = TRUE),
          AUC_1st_ML_Locked = metrics_1st$AUC,
          Accuracy_1st_ML_Locked = metrics_1st$Accuracy,
          Sensitivity_1st_ML_Locked = metrics_1st$Sensitivity,
          Specificity_1st_ML_Locked = metrics_1st$Specificity,
          F1_1st_ML_Locked = metrics_1st$F1,
          AUC_2nd_BPWV_Locked = metrics_bpwv$AUC,
          Accuracy_2nd_BPWV_Locked = metrics_bpwv$Accuracy,
          Sensitivity_2nd_BPWV_Locked = metrics_bpwv$Sensitivity,
          Specificity_2nd_BPWV_Locked = metrics_bpwv$Specificity,
          F1_2nd_BPWV_Locked = metrics_bpwv$F1,
          CIndex_2nd_BPWV = unname(.cb["C"]),   # [2ND-TIER 261026q] 티어 상위 20 · 동일 가중 · 예후 방향 sign(β)
          CIndex_Events = unname(.cb["Events"]),
          Threshold_1st_ML_From_TRAIN = threshold_1st,
          Threshold_2nd_BPWV_From_TRAIN = threshold_bpwv,
          Role = .cohort_role(cohort_id),   # [FIX-A1]
          Axis = .cohort_axis(cohort_id),                 # [EVAL-AXIS]
          Evidence = .cohort_evidence(cohort_id),
          Eval_Unit = .unit_label, N_Unit = .n_unit,      # [EVAL-UNIT]
          AUC_1st_ML_Unit = .auc1_unit, AUC_2nd_BPWV_Unit = .aucb_unit,
          Metric_Scope = if (cohort_id == "TRAIN")   # [FIX-A3]
            "TRAIN resubstitution — not for reporting (use OOF AUC)" else
            "AUC primary; threshold metrics not transferable (per-cohort z-score)",
          stringsAsFactors = FALSE
        )
      )
      
      locked_prediction_log <- rbind(
        locked_prediction_log,
        data.frame(
          Cohort = cohort_id,
          Sample = prepped$samples,
          Truth = as.character(prepped$data$Group),
          Score_1st_ML_Locked = first_score,
          Pred_1st_ML_Locked = ifelse(first_score >= threshold_1st, "Case", "Control"),
          Score_2nd_BPWV_Locked = bpwv_score,
          Score_2nd_Prognostic_Locked = prog_score,                               # [2ND-TIER 261026q] 티어 상위 20 · sign(β) 동일 가중
          Pred_2nd_BPWV_Locked = ifelse(bpwv_score >= threshold_bpwv, "Case", "Control"),
          stringsAsFactors = FALSE
        )
      )
      
      missing_first <- setdiff(locked_first_features, prepped$available_features)
      missing_bpwv <- setdiff(names(locked_bpwv_weights), prepped$available_features)
      locked_missing_log <- rbind(
        locked_missing_log,
        data.frame(
          Cohort = cohort_id,
          Method = c("1st_ML_Locked", "2nd_BPWV_Locked"),
          Required_Markers = c(length(locked_first_features), length(locked_bpwv_weights)),
          Available_Markers = c(length(setdiff(locked_first_features, missing_first)),
                                length(setdiff(names(locked_bpwv_weights), missing_bpwv))),
          Missing_Markers = c(paste(missing_first, collapse = ", "),
                              paste(missing_bpwv, collapse = ", ")),
          stringsAsFactors = FALSE
        )
      )
      
      message(sprintf("   -> [%s] locked validation: 1st AUC=%s | 2차 티어 AUC=%s | 2차 C-index(예후 방향 sign β)=%s",
                      cohort_id,
                      ifelse(is.na(metrics_1st$AUC), "NA", sprintf("%.3f", metrics_1st$AUC)),
                      ifelse(is.na(metrics_bpwv$AUC), "NA", sprintf("%.3f", metrics_bpwv$AUC)),
                      ifelse(is.na(.cb["C"]), "NA", sprintf("%.3f", .cb["C"]))))
    }
    
    locked_formula_spec <- data.frame(
      Method = c("1st_ML_Locked", "2nd_BPWV_Locked"),
      Training_Derived_Object = c(final_model_name, "2nd tier top-20 (Master_Rank S>R>C) x equal weights: sign(logFC) [AUC] / sign(beta) [C-index]"),
      Marker_Count = c(length(locked_first_features), length(locked_bpwv_weights)),
      Threshold_From_TRAIN = c(threshold_1st, threshold_bpwv),
      GEO_Rule = c("predict() only; no refit and no feature reselection",
                   "fixed weighted-sum risk score only; no refit and no feature reselection"),
      stringsAsFactors = FALSE
    )
    
    bpwv_weight_sheet <- data.frame(
      Gene = names(locked_bpwv_weights),
      Locked_Weight = as.numeric(locked_bpwv_weights), Locked_Weight_Prognostic = as.numeric(locked_prog_weights[names(locked_bpwv_weights)]),
      stringsAsFactors = FALSE
    )
    
    locked_geo_selected_top20_markers <- extract_geo_selected_markers(
      locked_geo_formula_marker_ranking,
      top_n = 20
    )
    
    locked_geo_selected_top20_wide <- if(nrow(locked_geo_selected_top20_markers) > 0) {
      locked_geo_selected_top20_markers %>%
        dplyr::select(Cohort, Test_Selected_Marker_Order, Marker) %>%
        pivot_wider(
          names_from = Test_Selected_Marker_Order,
          values_from = Marker,
          names_prefix = "Test_Top"
        )
    } else {
      data.frame()
    }
    
    if (!nrow(locked_geo_formula_marker_ranking)) {   # [2ND-TIER 261026q] 수식 재순위 생략 사유를 시트에 남긴다 (빈 시트 대신)
      .t2_note <- data.frame(Note = "[2ND-TIER 261026q] 2차가 티어 리스트(가중치 없음)로 바뀌어 GEO 수식 재순위는 생략 — 2차 결과는 S9t_2ndTier_TierList.xlsx", stringsAsFactors = FALSE)
      locked_geo_formula_marker_ranking <- .t2_note; locked_geo_formula_marker_overlap <- .t2_note
      locked_geo_selected_top20_markers <- .t2_note; locked_geo_selected_top20_wide <- .t2_note
    }
    write_xlsx(
      list(
        "Summary_ROC_AUC" = locked_validation_results,
        "Sample_Predictions" = locked_prediction_log,
        "TEST_Selected_Top20_Markers" = locked_geo_selected_top20_markers,
        "TEST_Selected_Top20_Wide" = locked_geo_selected_top20_wide,
        "Marker_Level_Validation" = locked_marker_validation_log,
        "GEO_Formula_Marker_Ranking" = locked_geo_formula_marker_ranking,
        "GEO_Top_Marker_Overlap" = locked_geo_formula_marker_overlap,
        "Missing_Markers" = locked_missing_log,
        "Locked_Formula_Spec" = locked_formula_spec,
        "FirstML_Prediction_Features" = data.frame(Gene = locked_first_features),
        "BPWV_Locked_Weights" = bpwv_weight_sheet
      ),
      file.path(eval_final_dir, "Locked_Training_Formula_GEO_Validation.xlsx")
    )
    
    saveRDS(
      list(
        locked_formula_spec = locked_formula_spec,
        locked_validation_results = locked_validation_results,
        locked_prediction_log = locked_prediction_log,
        locked_marker_validation_log = locked_marker_validation_log,
        locked_geo_formula_marker_ranking = locked_geo_formula_marker_ranking,
        locked_geo_formula_marker_overlap = locked_geo_formula_marker_overlap,
        locked_geo_selected_top20_markers = locked_geo_selected_top20_markers,
        locked_geo_selected_top20_wide = locked_geo_selected_top20_wide,
        locked_missing_log = locked_missing_log,
        locked_scaling_ablation = locked_scaling_ablation,   # [EXT-NORM]
        locked_db_only = locked_db_only,                     # [EVAL-AXIS]
        first_ml_model_name = final_model_name,
        first_ml_used_models = train_first$used_models,
        first_ml_prediction_features = locked_first_features,
        bpwv_locked_weights = locked_bpwv_weights, bpwv_locked_prog_weights = locked_prog_weights,
        threshold_1st = threshold_1st,
        threshold_bpwv = threshold_bpwv
      ),
      file.path(deliverables_dir, "06_Locked_Formula_GEO_Validation.rds")
    )
    # [EXT-NORM · EVAL-AXIS] 스케일링 3종 · DB_only 목록 · 평가축 정의 저장
    tryCatch({
      writexl::write_xlsx(list(
        Scaling_Ablation = if (nrow(locked_scaling_ablation)) locked_scaling_ablation else data.frame(Note = "외부 평가 코호트 없음"),
        DB_Only_Cohorts  = if (nrow(locked_db_only)) locked_db_only else data.frame(Note = "없음"),
        Policy = data.frame(
          Item = c("Track", "Eval_axis", "Primary_scaling", "Threshold_metrics", "Eval_unit", "Evidence"),
          Detail = c(COHORT_PLAN$track, paste(COHORT_PLAN$eval_axis, collapse = "/"),
                     "indep_z (통합형 S5-b 주분석과 동일)",
                     "frozen_z 에서만 이론적으로 전이 가능 — indep_z 임계값 지표는 보고 불가",
                     "TumorID 또는 환자×군 단위 집계가 주분석, 샘플 단위는 민감도",
                     "GSE263588 은 LIMITED (Primary 세포주)"), stringsAsFactors = FALSE)),
        file.path(deliverables_dir, "06b_External_Scaling_and_Axis.xlsx"))
      message("   ✅ [EXT-NORM] 06b_External_Scaling_and_Axis.xlsx 저장")
    }, error = function(e) message("   !! [EXT-NORM] 저장 실패: ", e$message))
    
    if(nrow(locked_validation_results) > 0) {
      plot_long <- locked_validation_results %>%
        dplyr::select(Cohort, AUC_1st_ML_Locked, AUC_2nd_BPWV_Locked) %>%
        pivot_longer(cols = c(AUC_1st_ML_Locked, AUC_2nd_BPWV_Locked),
                     names_to = "Method", values_to = "AUC") %>%
        filter(!is.na(AUC))
      
      p_locked <- ggplot(plot_long, aes(x = Cohort, y = AUC, fill = Method)) +
        geom_bar(stat = "identity", position = position_dodge(0.8), width = 0.7, color = "black") +
        geom_text(aes(label = round(AUC, 3)), position = position_dodge(0.8),
                  vjust = -0.5, fontface = "bold", size = 3) +
        geom_hline(yintercept = 0.5, linetype = "dashed", color = "grey40") +
        scale_fill_manual(values = c("AUC_1st_ML_Locked" = "#4981BF",
                                     "AUC_2nd_BPWV_Locked" = "#E41A1C"),
                          labels = c("1st ML locked model", "2nd tier top-20 (equal weights)")) +
        theme_bw() + coord_cartesian(ylim = c(0, 1.05)) +
        labs(title = "Locked Training Formula Validation on GEO Cohorts",
             subtitle = "GEO uses TRAIN-fixed markers, model objects, weights, and thresholds only",
             x = "Dataset ID", y = "ROC-AUC Score") +
        theme(axis.text.x = element_text(angle = 30, hjust = 1, face = "bold"),
              legend.position = "bottom",
              legend.title = element_blank())
      
      save_triple_combo(p_locked, eval_final_dir, "Locked_Training_Formula_GEO_Validation_Plot", width = 11, height = 6)
    }
    
    message("✅ [Locked Validation] TRAIN 확정 수식/모델의 TEST-GEO 독립 적용 결과 저장 완료.")
  }, error = function(e) message("!! Locked Formula GEO Validation Error: ", e$message))
  
  # ══════════════════════════════════════════════════════════════════════════
  # [ARR] 외부검증 2 — 마이크로어레이 독립 검증 (순위 기반) · 통합형 L8143~8538 이식
  #  ★왜 별도인가★ 어레이는 형광 강도 포화로 logFC 가 왜곡된다 (통합형 시뮬레이션):
  #    logFC 상관 RNA-seq 0.99 vs 어레이 0.71 · 부호일치 53.9% · 등가판정 14.8%→55.4%
  #  ★정책★ to_log2tpm 미적용 · Frozen_Scaler 미적용 · 코호트 내부 z/순위만 · EXPLORATORY
  #         확증 결과(RNA-seq)와 같은 표에 놓지 않는다
  #  이식 시 변경: 마커셋 = 이 트랙의 locked 마커 · 참조(Δ, HR) = 이 트랙의 DEG·Cox
  #               대비는 트랙 축을 따른다 (N-P: Normal vs Primary / P-R: Primary vs Recurrence)
  #  검정: A 마커 정보량(순열) · A2 트랙 대비 AUC · B Δ 순위 재현 · C 예후(KM) · D ssGSEA 경로
  # ══════════════════════════════════════════════════════════════════════════
  if (isTRUE(ARRAY_CFG$run)) {
    message("\n--- 🔬 [ARR] 마이크로어레이 독립 검증 (순위 기반 · 외부검증 2) ---")
    arr_log <- NULL
    tryCatch({
      .roots <- ARRAY_CFG$dirs
      .tg    <- ARRAY_CFG$gse
      .arr_dir <- if (exists("DB_DIR")) DB_DIR[["arr"]] else file.path(main_output_dir, "3_Array_RankOnly")
      dir.create(.arr_dir, showWarnings = FALSE, recursive = TRUE)
      .c1 <- if (identical(COHORT_PLAN$track, "P-R")) "Primary" else "Normal"      # 대조
      .c_surv <- if (identical(COHORT_PLAN$track, "N-P")) "Primary" else "Recurrence"   # [FIX-ARR-SURVGRP 261017j] 생존 검정 대상군 = 트랙의 Cox 군 (H5 와 같은 원칙)
      .c2 <- if (COHORT_PLAN$track %in% c("P-R", "N-R")) "Recurrence" else "Primary"  # 사례 [NR]

      ## ── 마커셋: 이 트랙의 locked 마커 (make.names 로 바뀐 '.' 은 '-' 로 복원 시도) ──
      .fix <- function(g) unique(c(g, gsub(".", "-", g, fixed = TRUE)))
      .gs <- list()
      if (exists("locked_bpwv_weights") && length(locked_bpwv_weights)) .gs$Locked_BPWV <- .fix(names(locked_bpwv_weights))
      if (exists("locked_first_features") && length(locked_first_features)) .gs$Locked_1st <- .fix(locked_first_features)
      if (!length(.gs)) stop("locked 마커 부재 — Script 5 locked validation 이 먼저 실행되어야 한다")
      message(sprintf("   [ARR] 마커셋: %s", paste(names(.gs), vapply(.gs, length, 1L), sep = "=", collapse = " · ")))

      ## ── 참조: 이 트랙의 학습 Δ(logFC) · HR ──
      .ref <- NULL
      .dg <- if (exists("deg_res") && is.data.frame(deg_res)) deg_res else NULL
      if (!is.null(.dg) && all(c("Gene", "logFC") %in% names(.dg))) .ref <- data.frame(Gene = .dg$Gene, logFC = .dg$logFC)
      if (!is.null(.ref) && exists("surv_check_full") && is.data.frame(surv_check_full) && nrow(surv_check_full))
        .ref$HR <- surv_check_full$HR[match(.ref$Gene, surv_check_full$Gene)]

      ## [FIX-ARR-RELABEL 261018n] 가공 행렬의 행 이름을 HG-U133 Plus 2.0 블록 순서로 되돌린다 (spec$relabel$rule = 'U133P2_blocks')
      ##   값 순서 = [머리 head 행(AFFX 대조)][U133A: S1·A2·S2 를 C 정렬][U133B 를 C 정렬][Plus 신규를 C 정렬] — 파일 행 수에서 잘림 (끝 head 개 없음)
      ##   이름 종류: P = 7자리(Plus 신규) · B = 6자리 222385 이상 · A2 = 6자리 200000–222384 · S1 = 그 밖에 1 로 시작 · S2 = 그 밖의 옛 ID
      ##   파일 이름의 종류별 개수가 spec$relabel$expect 와 다르면 되돌리지 않고 NULL (→ 원래 이름 그대로 · 정합 점검이 걸러 냄)
      ##   sort = 'C' (Affymetrix 표 순서) · 'both' 면 C · ICU 정렬이 다른 행을 버린다 · drop_plus = TRUE 면 Plus 신규 행을 버린다
      .relabel_u133p2 <- function(ids, X, rl, gse) {
        if (!identical(rl$rule, 'U133P2_blocks')) { message(sprintf('   ⚠️ [ARR-RELABEL] %s: 모르는 규칙 %s — 되돌리지 않음', gse, rl$rule %||% 'NULL')); return(NULL) }
        pre <- sub("_.*$", "", ids); nd <- nchar(pre); num <- suppressWarnings(as.numeric(pre))
        cls <- ifelse(is.na(num), "X", ifelse(nd >= 7, "P", ifelse(nd == 6 & num >= 222385, "B", ifelse(nd == 6 & num >= 200000, "A2",
               ifelse(substr(pre, 1, 1) == "1", "S1", "S2")))))
        cnt <- table(factor(cls, levels = c("S1", "A2", "S2", "B", "P", "X"))); ex <- rl$expect
        if (anyDuplicated(ids) || (!is.null(ex) && !all(as.integer(cnt[names(ex)]) == as.integer(ex)))) {
          message(sprintf('   ⚠️ [ARR-RELABEL] %s: 행 이름 구성이 규칙을 확인한 파일과 다름 (%s · 기대 %s) — 되돌리지 않음', gse,
                          paste(names(cnt), cnt, sep = '=', collapse = ' '), paste(names(ex), ex, sep = '=', collapse = ' ')))
          return(NULL)
        }
        h <- as.integer(rl$head %||% 0L); A <- cls %in% c("S1", "A2", "S2")
        srtC <- function(v) sort(v, method = "radix")
        TC <- c(rep(NA_character_, h), srtC(ids[A]), srtC(ids[cls == "B"]), srtC(ids[cls == "P"]))[seq_along(ids)]
        amb <- NA_integer_
        if (requireNamespace("stringi", quietly = TRUE)) {     # C · ICU 정렬이 다르게 주는 행 (옛 짧은 ID 주변) — 수만 센다
          srtI <- function(v) stringi::stri_sort(v, opts_collator = stringi::stri_opts_collator(locale = "en_US"))
          TI <- c(rep(NA_character_, h), srtI(ids[A]), srtI(ids[cls == "B"]), srtI(ids[cls == "P"]))[seq_along(ids)]
          dif <- !is.na(TC) & !is.na(TI) & TC != TI; amb <- sum(dif)
          if (identical(rl$sort, 'both')) TC[dif] <- NA
        }
        plus <- !is.na(TC) & TC %in% ids[cls == "P"]
        if (!isFALSE(rl$drop_plus)) TC[plus] <- NA
        keep <- !is.na(TC)
        xs <- c("214218_s_at", "221728_x_at", "224588_at", "224590_at"); ys <- c("201909_at", "205000_at", "206700_s_at", "204409_s_at")   # XIST 4 · Y 4
        .rxy <- function(lab) { xi <- which(lab %in% xs); yi <- which(lab %in% ys); if (length(xi) < 2 || !length(yi)) return(NA_real_)
                                suppressWarnings(stats::cor(colMeans(X[xi, , drop = FALSE]), colMeans(X[yi, , drop = FALSE]))) }
        info <- sprintf('규칙 %s · 머리 %d행(AFFX 대조) 버림 · U133A %d · U133B %d · Plus 신규 %d행 %s · C·ICU 정렬 차이 %s행 (%s 정렬) · 남는 행 %d · XIST ↔ Y r %.2f → %.2f',
                        rl$rule, h, sum(A), sum(cls == 'B'), sum(plus), if (isFALSE(rl$drop_plus)) '유지' else '버림', if (is.na(amb)) '?' else amb,
                        if (identical(rl$sort, 'both')) 'C·ICU 다르면 버림 —' else 'C', sum(keep), .rxy(ids), .rxy(TC))
        message(sprintf('   [ARR-RELABEL] %s: %s', gse, info))
        list(ids = TC[keep], X = X[keep, , drop = FALSE], info = info)
      }

      ## [FIX-ARR-ALT 261017l] series_matrix 대신 제출자가 따로 올린 발현 행렬을 읽는다 (REMBRANDT GSE108474_REMBRANDT_GeneExpression.txt)
      ##   행 ID: series_matrix 와 같은 GPL570 프로브 · Brainarray '<Entrez>_at' · Entrez 숫자 · Ensembl · RefSeq · 유전자 심볼 — 자동 판별
      ##   열 → GSM — 아래 길을 모두 해 보고 가장 많이 맞는 길을 쓴다 [FIX-ARR-MAP 261017m]
      ##     ① 열 이름이 GSM  ② series_matrix 표본 정보와 직접: 원본 CEL 이름(supplementary_file) · title · description · source · 특성
      ##     ③ 대응표(spec$map): 열 이름과 맞는 열 → 대응표의 다른 열 ↔ series_matrix 표본 정보(GSM 포함)  ④ 열 이름이 title 로 시작
      ##   R 이 숫자로 시작하는 이름 앞에 붙인 X 는 떼고 비교 (REMBRANDT 대응표 BIOSPECIMEN_ID = X00518392_U133P2 · 발현 열 = 00518392_U133P2)
      ##   겹치는 키(같은 title 두 어레이 등)와 같은 GSM 으로 맞은 두 열은 버린다 · 맞춘 열이 10개 미만이면 오류 → 로더가 series_matrix 로 돌아간다 (그러면 정합 점검이 걸러 낸다)
      .alt_expr <- function(gse, dirs, spec, pd, sm_ids) {
        if (is.null(spec) || is.null(spec$expr)) return(NULL)
        fl <- unlist(lapply(dirs[dir.exists(dirs)], function(d) list.files(d, recursive = TRUE, full.names = TRUE)))
        .find <- function(rx) { f <- fl[grepl(rx, basename(fl), ignore.case = TRUE) & grepl("\\.(txt|tsv|csv)(\\.gz)?$", basename(fl), ignore.case = TRUE)]
                                if (length(f)) f[order(-file.size(f))][1] else NA_character_ }
        fe <- .find(spec$expr)
        if (is.na(fe)) {
          message(sprintf("   ⚠️ [ARR-ALT] %s: 대체 발현 행렬 없음 (파일 이름 규칙 '%s') → series_matrix 값 사용", gse, spec$expr)); return(NULL)
        }
        d <- data.table::fread(fe, data.table = FALSE, showProgress = FALSE, check.names = FALSE)
        num <- vapply(d, is.numeric, TRUE)
        .idcol <- !num[1] || grepl("id|gene|probe|entrez|symbol|name|ref|^v1$", names(d)[1], ignore.case = TRUE)   # 첫 열 = 행 ID (숫자 Entrez 열도 · 이름 없는 행 이름 열 V1)
        if (!.idcol || !any(num[-1])) stop(sprintf("행 ID 열 · 숫자 열을 못 찾음 (첫 열 '%s')", names(d)[1]))
        num[1] <- FALSE
        ids <- trimws(as.character(d[[1]])); X <- as.matrix(d[, num, drop = FALSE])
        .rl_info <- NA_character_
        if (!is.null(spec$relabel)) {                                      # [FIX-ARR-RELABEL 261018n]
          rr <- .relabel_u133p2(ids, X, spec$relabel, gse)
          if (!is.null(rr)) { ids <- rr$ids; X <- rr$X; .rl_info <- rr$info }
        }
        .norm <- function(x) toupper(gsub("[^A-Za-z0-9]", "", sub("(\\.cel)?(\\.gz)?$", "", as.character(x), ignore.case = TRUE)))
        type <- if (mean(ids %in% sm_ids) >= 0.8) "gpl" else if (mean(grepl("^[0-9]+_at$", ids)) >= 0.9) "entrez_at" else
                if (mean(grepl("^[0-9]+$", ids)) >= 0.9) "entrez" else if (mean(grepl("^ENSG[0-9]+(_at)?$", ids)) >= 0.9) "ensembl" else
                if (mean(grepl("^[NX][MR]_[0-9]+(\\.[0-9]+)?(_at)?$", ids)) >= 0.9) "refseq" else "symbol"
        cn <- colnames(X); gsm <- NULL; how <- NA_character_
        .n2 <- function(x) sub("^X(?=[0-9])", "", .norm(x), perl = TRUE)   # R 이 붙인 X 를 뗀다 (X00518392_U133P2 → 00518392U133P2)
        .pdk <- function(f) {                                              # series_matrix 표본 정보 → 비교 키 (빈 값 · 겹치는 키는 NA)
          v <- if (f == "(GSM)") rownames(pd) else as.character(pd[[f]])
          if (grepl("supplementary_file", f)) v <- sub("^GSM[0-9]+_", "", basename(v))   # …/GSM2899720_00518392_U133P2.CEL.gz → 00518392_U133P2
          if (grepl("^characteristics", f)) v <- sub("^[^:]*:[[:space:]]*", "", v)
          k <- .n2(v); k[is.na(k) | !nzchar(k) | k %in% k[duplicated(k)]] <- NA; k
        }
        .nm <- function(g) if (is.null(g)) 0L else sum(!is.na(g) & g %in% rownames(pd))
        .pdf <- c("(GSM)", grep("supplementary_file|^title$|^description|^source_name|^characteristics", colnames(pd), value = TRUE))
        if (mean(grepl("^GSM[0-9]+", cn)) >= 0.5) { gsm <- sub("^(GSM[0-9]+).*$", "\\1", cn); how <- "열 이름이 GSM" }
        if (.nm(gsm) < length(cn)) {                                       # ② 열 이름 = series_matrix 의 원본 CEL 이름 · title 등
          hit <- lapply(.pdf, function(f) match(.n2(cn), .pdk(f))); nh <- vapply(hit, function(h) sum(!is.na(h)), 0L)
          if (max(nh) > .nm(gsm)) { gsm <- rownames(pd)[hit[[which.max(nh)]]]; how <- sprintf("series_matrix %s", .pdf[which.max(nh)]) }
        }
        if (.nm(gsm) < length(cn) && !is.null(spec$map)) {                 # ③ 대응표: 열 이름과 맞는 열 → 다른 열 ↔ series_matrix 표본 정보(GSM 포함)
          fm <- .find(spec$map)
          if (!is.na(fm)) {
            mp <- as.data.frame(data.table::fread(fm, data.table = FALSE, showProgress = FALSE, colClasses = "character"))
            ov <- vapply(mp, function(v) mean(.n2(cn) %in% .n2(v)), 0); kc <- names(mp)[which.max(ov)]
            if (max(ov) >= 0.5) {
              best <- list(n = 0L)
              for (oc in setdiff(names(mp), kc)) for (f in .pdf) {
                r <- match(.n2(mp[[oc]]), .pdk(f)); n <- sum(!is.na(r))
                if (n > best$n) best <- list(n = n, r = r, oc = oc, f = f)
              }
              if (best$n > 0) {
                u <- !is.na(best$r)                                        # 이 시리즈 표본으로 이어지는 대응표 행만 (복제수 GSM 행 등은 버림)
                g3 <- rownames(pd)[best$r[u]][match(.n2(cn), .n2(mp[[kc]][u]))]
                if (.nm(g3) > .nm(gsm)) { gsm <- g3; how <- sprintf("대응표 %s: %s → %s ↔ series_matrix %s", basename(fm), kc, best$oc, best$f) }
              }
            }
          }
        }
        if (.nm(gsm) < 0.5 * length(cn)) {                                 # ④ 열 이름이 title 로 시작 (예: HF0088_U133P2)
          nt <- .pdk("title")
          m4 <- vapply(.n2(cn), function(z) { h <- which(!is.na(nt) & startsWith(z, nt)); if (length(h) == 1) h else NA_integer_ }, 1L)
          if (sum(!is.na(m4)) > .nm(gsm)) { gsm <- rownames(pd)[m4]; how <- "series_matrix title 앞부분" }
        }
        if (is.null(gsm)) gsm <- rep(NA_character_, length(cn))
        amb <- !is.na(gsm) & gsm %in% gsm[duplicated(gsm) & !is.na(gsm)]   # 두 열이 같은 GSM 으로 맞으면 어느 쪽인지 모르므로 둘 다 버린다
        ok <- !is.na(gsm) & !amb & gsm %in% rownames(pd)
        message(sprintf("   [ARR-ALT] %s: %s · %d 행(%s) × %d 열 → GSM 매칭 %d (%s) · 같은 GSM 으로 겹쳐 버린 열 %d · 최대값 %.1f · NA %d",
                        gse, basename(fe), nrow(X), type, ncol(X), sum(ok), how, sum(amb), suppressWarnings(max(X, na.rm = TRUE)), sum(is.na(X))))
        if (sum(ok) < 10) stop(sprintf("열 → GSM 매칭 %d개 < 10 (열 이름 예: %s)", sum(ok), paste(utils::head(cn, 3), collapse = ", ")))
        X <- X[, ok, drop = FALSE]; colnames(X) <- gsm[ok]; rownames(X) <- make.unique(ids)
        attr(X, "ids") <- ids; attr(X, "row_type") <- type; attr(X, "file") <- basename(fe); attr(X, "orig") <- cn[ok]; attr(X, "how") <- how; attr(X, "relabel") <- .rl_info
        X
      }

      ## ── 어레이 로드 (스케일 변환 없음) — 통합형 ARR-6 경로 탐색 ──
      .load_arr <- function(gse) {
        .num <- sub("^GSE", "", gse, ignore.case = TRUE)
        .pat <- sprintf("(?:%s|(?<![0-9])%s(?![0-9]))", gse, .num)
        .fp <- NA_character_
        for (r in .roots) { if (!dir.exists(r)) next
          .d <- c(r, list.dirs(r, recursive = TRUE))
          .dm <- .d[grepl(.pat, .d, ignore.case = TRUE, perl = TRUE)]
          .d  <- if (length(.dm)) c(.dm, r) else .d
          for (dd in .d) {
            .f <- list.files(dd, full.names = TRUE)
            .f <- .f[grepl(gse, basename(.f), TRUE) & grepl("series_matrix", basename(.f), TRUE)]
            if (length(.f)) {   # [FIX-ARR-PLAT 261017i] 한 폴더에 플랫폼별 파일이 여럿이면 큰 파일(전사체 어레이)부터 — 구: 이름순 첫 파일
              .f <- .f[order(-file.size(.f))]
              if (length(.f) > 1) message(sprintf("   [ARR] %s: series_matrix %d개 — %s 사용 (나머지 %s)", gse, length(.f),
                                                  basename(.f[1]), paste(basename(.f[-1]), collapse = ", ")))
              .fp <- .f[1]; break } }
          if (!is.na(.fp)) break }
        if (is.na(.fp)) stop(sprintf("series_matrix 미발견 (검색: %s)", paste(.roots, collapse = ", ")))
        message(sprintf("   [ARR] %s → %s", gse, basename(.fp)))
        .g <- GEOquery::getGEO(filename = .fp, GSEMatrix = TRUE)
        if (inherits(.g, "list")) .g <- .g[[1]]
        .E <- Biobase::exprs(.g); .pd <- Biobase::pData(.g); .fd <- Biobase::fData(.g)
        ## [FIX-ARR-ALT 261017l] 대체 발현 행렬이 있으면 값을 바꾼다 (pData 는 series_matrix 그대로) · series_matrix 에서 값이 전부 NA 인 어레이(제출자 QC 탈락)는 계속 제외
        .src <- "series_matrix"
        .alt <- tryCatch(.alt_expr(gse, .roots, ARRAY_CFG$alt[[gse]], .pd, rownames(.E)), error = function(e) {
          message(sprintf("   ⚠️ [ARR-ALT] %s: 대체 행렬 읽기 실패 — %s → series_matrix 값 사용", gse, conditionMessage(e))); NULL })
        if (!is.null(.alt)) {
          .na_sm <- colnames(.E)[colSums(!is.na(.E)) == 0]; .sm_val <- setdiff(colnames(.E), .na_sm)   # [FIX-ARR-MAP 261017m]
          .cc <- setdiff(intersect(colnames(.alt), colnames(.E)), .na_sm); .ty <- attr(.alt, "row_type"); .id <- attr(.alt, "ids")
          if (.ty == "gpl") {
            .rr <- intersect(rownames(.alt), rownames(.E)); .E <- .alt[.rr, .cc, drop = FALSE]; .fd <- .fd[.rr, , drop = FALSE]
          } else {
            .E <- .alt[, .cc, drop = FALSE]
            .fd <- if (.ty == "symbol") data.frame(Symbol = .id, row.names = rownames(.E), stringsAsFactors = FALSE) else
                   if (.ty == "entrez") data.frame(Symbol = unname(AnnotationDbi::mapIds(org.Hs.eg.db::org.Hs.eg.db, .id, "SYMBOL", "ENTREZID", multiVals = "first")),
                                                 row.names = rownames(.E), stringsAsFactors = FALSE) else
                   if (.ty == "ensembl") data.frame(Symbol = unname(AnnotationDbi::mapIds(org.Hs.eg.db::org.Hs.eg.db, sub("_at$", "", .id), "SYMBOL", "ENSEMBL", multiVals = "first")),
                                                  row.names = rownames(.E), stringsAsFactors = FALSE) else
                   if (.ty == "refseq") data.frame(Symbol = unname(AnnotationDbi::mapIds(org.Hs.eg.db::org.Hs.eg.db, sub("(\\.[0-9]+)?(_at)?$", "", .id), "SYMBOL", "REFSEQ", multiVals = "first")),
                                                  row.names = rownames(.E), stringsAsFactors = FALSE) else
                   data.frame(row.names = rownames(.E))   # entrez_at → 아래 Brainarray(ENTREZG) 경로
          }
          .src <- attr(.alt, "file")
          message(sprintf("   [ARR-ALT] %s: series_matrix 값 대신 %s — 행 %d · 어레이 %d | series_matrix 에서 값이 전부 NA 라 제외 %d (그중 대체 행렬에 열이 있던 것 %d) · series_matrix 에 값이 있는데 대체 행렬에 없는 어레이 %d",
                          gse, .src, nrow(.E), ncol(.E), length(.na_sm), sum(colnames(.alt) %in% .na_sm), length(setdiff(.sm_val, colnames(.alt)))))
        }
        ## [FIX-ARR-NA 261017i] 발현값이 전부 NA 인 표본 · NA 가 남은 프로브 제거 (진단: GSE108474 NA 436,904 = 54,613 프로브 × 8 표본)
        ##   구: 코호트 내 z 에서 NA 가 0 으로 바뀌어 그 표본이 '평균 표본' 처럼 AUC · Δ 에 들어갈 수 있었다
        .na_col <- colSums(!is.na(.E)) == 0
        if (any(.na_col)) {
          message(sprintf("   [ARR] %s: 발현값이 전부 NA 인 표본 %d개 제거 — %s", gse, sum(.na_col),
                          paste(utils::head(colnames(.E)[.na_col], 10), collapse = ", ")))
          .E <- .E[, !.na_col, drop = FALSE]
        }
        .na_row <- rowSums(is.na(.E)) > 0
        if (any(.na_row)) {
          message(sprintf("   [ARR] %s: NA 가 남은 프로브 %d개 (%.2f%%) 제거", gse, sum(.na_row), 100 * mean(.na_row)))
          .E <- .E[!.na_row, , drop = FALSE]; .fd <- .fd[!.na_row, , drop = FALSE]
        }
        ## probe → symbol (다중매핑은 첫 번째, 중복은 평균발현 최대 프로브)
        ## [FIX-ARR-SYM] 플랫폼마다 심볼 열 이름이 다르다. 구 코드는 4개 이름의 정확 일치만 인정해서
        ##   Illumina(GPL6884 'Symbol'), Affymetrix Exon/Gene ST('gene_assignment'),
        ##   Brainarray ENTREZG('숫자_at' ID) 플랫폼이 "주석 열 없음"으로 로드 실패했다.
        .cn <- colnames(.fd)
        .sc <- .cn[match(c("gene symbol", "gene_symbol", "symbol", "ilmn_gene"), tolower(.cn))]
        .sc <- .sc[!is.na(.sc)][1]
        if (!is.na(.sc)) {
          .sy <- sub("\\s*///.*$", "", trimws(as.character(.fd[[.sc]])))
        } else if ("gene_assignment" %in% .cn) {            # "NM_xxx // SYMBOL // 설명 // ..." 의 두 번째 항목
          .sy <- vapply(strsplit(as.character(.fd$gene_assignment), " // ", fixed = TRUE),
                        function(z) if (length(z) >= 2) trimws(z[2]) else NA_character_, "")
        } else if (mean(grepl("^[0-9]+_at$", rownames(.E))) > 0.9 &&
                   requireNamespace("org.Hs.eg.db", quietly = TRUE)) {  # Brainarray ENTREZG: ID = Entrez + "_at"
          .sy <- unname(AnnotationDbi::mapIds(org.Hs.eg.db::org.Hs.eg.db, keys = sub("_at$", "", rownames(.E)),
                                              column = "SYMBOL", keytype = "ENTREZID", multiVals = "first"))
        } else stop("프로브→심볼 주석 열 없음 (GPL 주석 확인)")
        .k <- !is.na(.sy) & .sy != "" & .sy != "---"
        .E <- .E[.k, , drop = FALSE]; .sy <- .sy[.k]
        .o <- order(.sy, -rowMeans(.E, na.rm = TRUE))
        .E <- .E[.o, , drop = FALSE]; .sy <- .sy[.o]
        .E <- .E[!duplicated(.sy), , drop = FALSE]; rownames(.E) <- .sy[!duplicated(.sy)]
        if (nrow(.E) < 5000) stop(sprintf("심볼로 바꾼 유전자 %d개 < 5000 — miRNA · 소형 패널 파일로 보임 (%s) [FIX-ARR-PLAT 261017i]", nrow(.E), basename(.fp)))
        ## ★스케일 변환 없음★ RMA log2 유지. 원자료(선형)면 log2 만
        if (suppressWarnings(max(.E, na.rm = TRUE)) > 100) {   # [FIX-ARR-NEG 261017g] 구: log2(음수 + 1) → NaN
          .nneg <- sum(.E < 0, na.rm = TRUE)
          if (.nneg) message(sprintf("   [ARR] %s: 음수 강도 %d개 (%.2f%%) → 0 으로 바꾼 뒤 log2", gse, .nneg, 100 * .nneg / max(1, sum(!is.na(.E)))))
          .E <- log2(pmax(.E, 0) + 1)
        }
        .E <- canonicalize_genes(.E, paste0("ARR_", gse))
        .pd$Sample <- rownames(.pd)
        list(EX = .E, pd = .pd, file = basename(.fp), src = .src)
      }

      ## ── 라벨 (title · characteristics · source 결합) — 통합형 ARR-3 + Recurrence ──
      .lab <- function(pd) {
        .cx <- grep("title|characteristics|source", colnames(pd), TRUE)
        .tx <- apply(pd[, .cx, drop = FALSE], 1, function(r) paste(as.character(r), collapse = " | "))
        ## [FIX-ARR-LAB 261017i] 진단 · IDH 를 특성의 key 로도 읽고, 구 규칙이 놓친 표기를 잡는다 (진단 261017 로 확인)
        ##   · GSE111260 'diagnosis: pGBM' 36개가 Other_glioma 로 빠졌다 — '\bGBM\b' 는 'pGBM' 에 안 걸린다 (p 와 G 사이에 단어 경계가 없다)
        ##   · 'grade: 2' 처럼 콜론이 붙은 등급 · AIII · OIII · OAII 표기 · 진단값 'normal' · 'mixed' 를 규칙에 넣는다
        ##   · IDH 특성이 있으면(GSE16011 등) IDH-mutant 를 뺀다 — RNA-seq 코호트와 같은 WHO 2021 기준
        .kvp <- function(key_rx) {
          out <- rep(NA_character_, nrow(pd))
          for (cl in grep("^characteristics_ch1", colnames(pd), value = TRUE)) {
            v <- as.character(pd[[cl]])
            k <- tolower(trimws(sub(":.*$", "", v)))
            hit <- is.na(out) & !is.na(v) & grepl(":", v, fixed = TRUE) & grepl(key_rx, k)
            out[hit] <- trimws(sub("^[^:]*:", "", v[hit]))
          }
          out
        }
        .dx  <- .kvp("^(diagnosis|disease|histolog|patholog|tumou?r type)")
        .idh <- .kvp("idh")
        .idh_mut <- grepl("mut|R132|R172|positive|^yes$|^mt$", .idh, ignore.case = TRUE) &
                    !grepl("wt|wild|^neg|^no$|^none$|^n\\.?d\\.?$", .idh, ignore.case = TRUE)
        .nrm_dx <- tolower(trimws(.dx)) %in% c("normal", "normal brain", "control", "healthy", "non-tumor", "non tumor", "nontumor", "non-tumour")
        .gbm    <- grepl("glioblastoma|\\b[pr]?GBM\\b", .tx, TRUE)
        .nrm_ctx <- (grepl("non[- _]?tumou?r|normal brain|control|healthy", .tx, TRUE) | .nrm_dx) & !.gbm & !grepl("astrocytoma", .tx, TRUE)
        .comm    <- grepl("Qiagen|commercial|purchased", .tx, TRUE)   # [FIX-ARR-COMM 261017j] 상업용 구매 RNA 출처 문구
        .g <- dplyr::case_when(
          grepl("BioChain|Ambion|Clontech|Clonetech|pool of|First Choice", .tx, TRUE) ~ "Excluded_pooledRNA",
          grepl("secondary\\s*GBM|\\bsGBM\\b", .tx, TRUE)                             ~ "Excluded_sGBM",
          grepl("\\b(AII|AIII|OII|OIII|OAII|OAIII)\\b|grade\\s*:?\\s*(WHO\\s*)?(II|III|2|3)\\b", .tx, TRUE) ~ "Excluded_lowgrade",
          .idh_mut                                                                    ~ "Excluded_IDHmut",
          .nrm_ctx & .comm & isTRUE(ARRAY_CFG$exclude_commercial %||% TRUE)        ~ "Excluded_commercialRNA",   # [FIX-ARR-COMM 261017j]
          .nrm_ctx                                                                  ~ "Normal",
          .gbm & grepl("recurren|relapse|\\brGBM\\b", .tx, TRUE)                      ~ "Recurrence",
          .gbm                                                                        ~ "Primary",
          grepl("astrocytoma|oligodendroglioma|oligoastrocytoma|glioma|\\bmixed\\b", .tx, TRUE) ~ "Other_glioma",
          TRUE ~ "Unknown")
        ## [FIX-ARR-SURV 261017g] 생존 열 고르기 — 시간: overall/OS 열 우선 · PFS/DFS/재발/분자 열 제외 · 상태: 분자 '상태' 열 제외 + 값 앞머리로 코딩
        ##   구: 이름에 status 가 든 첫 열(예: 'idh1 status:ch1')을 생존 상태로 쓸 수 있었고, 값에 '1' 만 있어도(R132H) 사망으로 코딩했다.
        .t <- rep(NA_real_, nrow(pd)); .s <- rep(NA_real_, nrow(pd)); .tcol <- NA_character_; .scol <- NA_character_
        .bad <- "progress|pfs|disease.?free|dfs|relaps|recurr|idh|mgmt|mutat|methyl|codel|1p|19q|egfr|tert|atrx|p53|grade|histolog"
        .tcands <- unique(c(grep("overall|\\bos\\b", colnames(pd), TRUE, value = TRUE), grep("surviv|follow", colnames(pd), TRUE, value = TRUE)))
        for (cl in .tcands[!grepl(.bad, .tcands, TRUE)]) {
          .n <- suppressWarnings(as.numeric(gsub("[^0-9.]", "", as.character(pd[[cl]]))))
          if (sum(!is.na(.n)) > 0.5 * length(.n)) { .t <- .n; .tcol <- cl; break } }
        .scands <- grep("status|event|dead|death|censor|vital", colnames(pd), TRUE, value = TRUE)
        for (cl in .scands[!grepl(.bad, .scands, TRUE)]) {
          v <- tolower(trimws(sub("^[^:]*:\\s*", "", as.character(pd[[cl]]))))
          .ss <- dplyr::case_when(grepl("^(1\\b|dead|deceas|died|death)", v) ~ 1,
                                  grepl("^(0\\b|aliv|living|censor)", v) ~ 0, TRUE ~ NA_real_)
          if (grepl("censor", cl, TRUE) && all(v[!is.na(.ss)] %in% c("0", "1"))) .ss <- 1 - .ss   # censored = 1 은 생존(사건 없음)
          if (any(!is.na(.ss))) { .s <- .ss; .scol <- cl; break } }
        structure(data.frame(Sample = pd$Sample, Group = .g, Dx = .dx, OS_Time = .t, OS_Status = .s, stringsAsFactors = FALSE),
                  time_col = .tcol, status_col = .scol)
      }
      .row <- function(gse, test, metric, value, note)
        data.frame(Cohort = gse, Test = test, Metric = metric, Value = value, Note = note,
                   Track = COHORT_PLAN$track, Evidence = "EXPLORATORY", stringsAsFactors = FALSE)
      ## [FIX-ARR-CLIN 261017j] series_matrix 에 생존이 없는 코호트(REMBRANDT)는 GEO 보충 임상표에서 생존을 붙인다
      ##   파일: ARRAY_CFG$dirs 아래에서 이름이 ARRAY_CFG$clin[[gse]] 정규식과 맞는 표 (txt · tsv · csv · xlsx, gz 가능) — 여럿이면 가장 큰 파일
      ##   열: ID = SUBJECT_ID 우선 · 시간 = overall survival (월이면 × 30.4 일) · 상태 = event/vital/status (PFS · 분자 열 제외)
      ##   맞추기: 표본 title 과 ID 를 영숫자만 남겨 비교 → 절반도 안 맞으면 숫자만 (임상표 안에서 겹치는 키는 버림)
      ##   한 환자에 어레이가 여럿이면 첫 어레이에만 생존을 둔다 (생존 검정에서 환자 중복 방지) · series_matrix 에 생존이 있으면 손대지 않는다
      .attach_clin <- function(gse, m, pd, dirs, pat) {
        if (is.null(pat) || length(pat) != 1 || is.na(pat) || !nzchar(pat)) return(m)
        if (any(!is.na(m$OS_Time))) return(m)
        fl <- unlist(lapply(dirs[dir.exists(dirs)], function(d) list.files(d, recursive = TRUE, full.names = TRUE)))
        fl <- fl[grepl(pat, basename(fl), ignore.case = TRUE) & grepl("\\.(txt|tsv|csv|xlsx?)(\\.gz)?$", basename(fl), ignore.case = TRUE)]
        if (!length(fl)) {
          message(sprintf("   ⚠️ [ARR-CLIN] %s: 임상표 없음 (파일 이름 규칙 '%s' · 폴더 %s) → 생존 검정 미실행", gse, pat, paste(dirs, collapse = ", ")))
          return(m)
        }
        fp <- fl[order(-file.size(fl))][1]
        cl <- tryCatch(if (grepl("\\.xlsx?$", fp, ignore.case = TRUE)) as.data.frame(readxl::read_excel(fp)) else
                         as.data.frame(data.table::fread(fp, data.table = FALSE, showProgress = FALSE)), error = function(e) NULL)
        if (is.null(cl) || !nrow(cl)) { message(sprintf("   ⚠️ [ARR-CLIN] %s: 임상표 읽기 실패 — %s", gse, basename(fp))); return(m) }
        cn <- colnames(cl); lc <- tolower(cn)
        .pick <- function(rx, bad = "^$") { i <- which(grepl(rx, lc) & !grepl(bad, lc)); if (length(i)) cn[i[1]] else NA_character_ }
        .bad  <- "progress|pfs|disease.?free|dfs|recur|relaps|idh|mgmt|mutat|methyl|codel|egfr|grade|karnof|kps"
        id_c <- .pick("^subject[ _.]?id$"); if (is.na(id_c)) id_c <- .pick("subject|patient|sample[ _.]?id|^id$")
        t_c  <- .pick("overall.?surviv.*month|^os.*month|surviv.*month", .bad)
        if (is.na(t_c)) t_c <- .pick("overall.?surviv|^os[ _.]?(time|days?|months?)$|surviv.*(day|time|year)", .bad)
        s_c  <- .pick("event.?os|os.?event|vital|death|dead|deceas|censor|^status$|surviv.*status", .bad)
        pid_c <- .pick("^parent[ _.]?id$")   # [FIX-ARR-CLIN 261017l] 환자 ID (있으면 환자 단위로 묶고 환자 행의 생존으로 채움)
        if (is.na(id_c) || is.na(t_c) || is.na(s_c)) {
          message(sprintf("   ⚠️ [ARR-CLIN] %s: 임상표 열을 못 찾음 (ID=%s · 시간=%s · 상태=%s) — 열 이름: %s", gse, id_c, t_c, s_c,
                          paste(utils::head(cn, 40), collapse = ", ")))
          return(m)
        }
        .unit <- if (grepl("month", t_c, TRUE)) 30.4 else if (grepl("year", t_c, TRUE)) 365.25 else 1
        .tt <- suppressWarnings(as.numeric(gsub("[^0-9.]", "", as.character(cl[[t_c]])))) * .unit
        .sv <- tolower(trimws(as.character(cl[[s_c]])))
        .ss <- dplyr::case_when(grepl("^(1|dead|deceas|died|death|yes|event)", .sv) ~ 1,
                                grepl("^(0|aliv|living|censor|no)", .sv) ~ 0, TRUE ~ NA_real_)
        if (grepl("censor", s_c, TRUE) && all(.sv[!is.na(.ss)] %in% c("0", "1"))) .ss <- 1 - .ss
        .pr <- if (!is.na(pid_c)) match(as.character(cl[[pid_c]]), as.character(cl[[id_c]])) else rep(NA_integer_, nrow(cl))
        .ft <- is.na(.tt) & !is.na(.pr); .fs <- is.na(.ss) & !is.na(.pr)
        .tt[.ft] <- .tt[.pr[.ft]]; .ss[.fs] <- .ss[.pr[.fs]]
        .ttl <- as.character(pd$title)[match(m$Sample, pd$Sample)]
        .map <- function(f) {
          kc <- f(cl[[id_c]]); ks <- f(.ttl)
          dk <- unique(kc[duplicated(kc) & nzchar(kc)])
          kc[kc %in% dk | !nzchar(kc)] <- NA
          list(idx = match(ks, kc), n_amb = length(dk))
        }
        mp <- .map(function(x) toupper(gsub("[^A-Za-z0-9]", "", as.character(x)))); .how <- "영숫자"
        if (sum(!is.na(mp$idx)) < 0.5 * nrow(m)) {
          mp2 <- .map(function(x) gsub("[^0-9]", "", as.character(x)))
          if (sum(!is.na(mp2$idx)) > sum(!is.na(mp$idx))) { mp <- mp2; .how <- "숫자만" }
        }
        idx <- mp$idx
        .key <- if (!is.na(pid_c)) { k <- as.character(cl[[pid_c]])[idx]; ifelse(is.na(k) | !nzchar(k), paste0("row", idx), k) } else as.character(idx)
        .first <- !duplicated(ifelse(is.na(idx), paste0("NA_", seq_along(idx)), .key))   # [FIX-ARR-CLIN 261017l] 환자 단위
        .use <- !is.na(idx) & .first
        m$OS_Time[.use] <- .tt[idx[.use]]; m$OS_Status[.use] <- .ss[idx[.use]]
        .ok <- .use & !is.na(m$OS_Time) & m$OS_Time > 0 & !is.na(m$OS_Status)
        message(sprintf("   [ARR-CLIN] %s: %s · ID=%s · 환자=%s · 시간=%s (×%s → 일) · 상태=%s | 임상표 %d행 · 매칭(%s) %d/%d 표본 · 같은 환자 추가 어레이 %d · 겹치는 키 %d · 환자 행에서 채운 생존 %d | 생존 있음: %s",
                        gse, basename(fp), id_c, pid_c, t_c, .unit, s_c, nrow(cl), .how, sum(!is.na(idx)), nrow(m), sum(!is.na(idx) & !.first), mp$n_amb,
                        sum((.ft | .fs)[idx[!is.na(idx)]]),
                        if (any(.ok)) paste(names(table(m$Group[.ok])), as.integer(table(m$Group[.ok])), sep = "=", collapse = " ") else "0"))
        attr(m, "clin_file") <- basename(fp)
        m
      }

      ## ── 학습 발현 (ARR-5 누수 검사용) ──
      .tr_ref <- if (exists("train_expr")) train_expr else if (exists("expr")) expr else NULL
      .arr_keep <- list()

      for (gse in .tg) {
        .r <- tryCatch(.load_arr(gse), error = function(e) {
          message(sprintf("   ⛔ [ARR] %s: %s", gse, conditionMessage(e))); NULL })
        if (is.null(.r)) { arr_log <- rbind(arr_log, .row(gse, "LOAD", "status", NA_real_, "로드 실패")); next }
        .m <- .lab(.r$pd); .EX <- .r$EX
        .m <- .m[match(colnames(.EX), .m$Sample), , drop = FALSE]
        .m <- .attach_clin(gse, .m, .r$pd, .roots, unname(ARRAY_CFG$clin[gse]))   # [FIX-ARR-CLIN 261017j]
        .clin_src <- attr(.m, "clin_file")

        # [ARR-4] SuperSeries 샘플 중복 차단 — title 중복 중 분산 큰 쪽(mRNA 어레이) 하나만
        .ti_all <- as.character(.r$pd$title %||% .r$pd$Sample)[match(colnames(.EX), .r$pd$Sample)]
        if (anyDuplicated(.ti_all)) {
          .nd <- sum(duplicated(.ti_all))
          .ord <- order(.ti_all, -apply(.EX, 2, var, na.rm = TRUE))
          .EX <- .EX[, .ord, drop = FALSE]; .ti2 <- .ti_all[.ord]
          .EX <- .EX[, !duplicated(.ti2), drop = FALSE]
          .m  <- .m[match(colnames(.EX), .m$Sample), , drop = FALSE]
          message(sprintf("   ⚠️ [ARR-4] %s: title 중복 %d개 제거 → %d 샘플", gse, .nd, ncol(.EX)))
          arr_log <- rbind(arr_log, .row(gse, "QC", "dup_removed", .nd, "SuperSeries 혼입 — title 중복 제거"))
        }
        message(sprintf("   [ARR %s] %d 유전자 × %d 샘플 | %s", gse, nrow(.EX), ncol(.EX),
                        paste(names(table(.m$Group)), as.integer(table(.m$Group)), sep = "=", collapse = " ")))
        ## [FIX-ARR-LAB 261017i] 어느 규칙에도 안 걸린 표본(Unknown · Other_glioma)의 진단값을 남긴다 — 라벨 규칙 누락을 로그에서 바로 확인
        .oth <- .m$Group %in% c("Unknown", "Other_glioma")
        if (any(.oth)) {
          .dxo <- ifelse(is.na(.m$Dx[.oth]) | !nzchar(.m$Dx[.oth]), "(진단 특성 없음)", .m$Dx[.oth])
          .tbo <- sort(table(.dxo), decreasing = TRUE)
          message(sprintf("   [ARR %s] Unknown · Other_glioma 의 진단값: %s", gse,
                          paste(names(.tbo), as.integer(.tbo), sep = "=", collapse = " · ")))
        }

        ## [FIX-ARR-QC 261017j] 발현값 정합 점검 — 성별이 섞인 코호트면 XIST 와 Y 염색체 유전자는 강한 음의 상관 (값 · 유전자 대응이 맞는지)
        .xg <- intersect("XIST", rownames(.EX)); .yg <- intersect(c("RPS4Y1", "DDX3Y", "KDM5D", "EIF1AY", "UTY"), rownames(.EX))
        .rx <- NA_real_
        if (length(.xg) && length(.yg) && ncol(.EX) >= 10) {
          .rx <- suppressWarnings(stats::cor(as.numeric(.EX[.xg, ]), colMeans(.EX[.yg, , drop = FALSE], na.rm = TRUE), use = "complete.obs"))
          message(sprintf("   [ARR-QC] %s: XIST ↔ Y 유전자(%s) r = %.2f%s", gse, paste(.yg, collapse = "·"), .rx,
                          if (!is.finite(.rx) || .rx > -0.5) " ⚠️ 약함 — 한쪽 성별만 있는 코호트가 아니면 발현값 · 프로브 대응을 확인" else " (정합)"))
          arr_log <- rbind(arr_log, .row(gse, "QC", "sex_gene_r", round(.rx, 3), sprintf("XIST vs %s — 강한 음의 상관이면 정합", paste(.yg, collapse = "·"))))
        }

        ## [FIX-ARR-QC 261017l] 정합 점검 실패 → 이 코호트의 검정을 모두 건너뛴다 (값이 유전자와 맞지 않으면 A · A2 · B · C · D 모두 의미가 없다)
        .qmax <- ARRAY_CFG$qc_sex_r_max %||% -0.3
        if (is.finite(.rx) && .rx > .qmax) {
          message(sprintf("   ⛔ [ARR-QC] %s: 발현값 정합 실패 (r = %.2f > %.2f · 값 출처 %s) — 이 코호트의 검정을 건너뜀", gse, .rx, .qmax, .r$src %||% "series_matrix"))
          arr_log <- rbind(arr_log, .row(gse, "QC", "integrity_fail", round(.rx, 3), sprintf("XIST ↔ Y 유전자 음의 상관 없음 (값 출처 %s) — 이 코호트 검정 미실행", .r$src %||% "series_matrix")))
          next
        }

        # [ARR-5] 학습셋 환자 중복 — ID 형식이 달라 ★z-score 후 프로파일 상관★ 으로 탐지
        #   배경 분포 기반 임계(med + 8·MAD, 상한 0.95). 검사 불가 시 조용히 넘어가지 않는다.
        if (is.null(.tr_ref)) {
          message(sprintf("   ⚠️ [ARR-5] %s: 학습 발현 부재 → ★누수 검사 불가★", gse))
          arr_log <- rbind(arr_log, .row(gse, "QC", "train_overlap", NA_real_, "학습 발현 부재 — 누수 검사 불가"))
        } else if (ncol(.EX) > 1) {
          .gc <- intersect(rownames(.EX), rownames(.tr_ref))
          if (length(.gc) >= 500) {
            .z1 <- t(scale(t(.EX[.gc, , drop = FALSE]))); .z2 <- t(scale(t(.tr_ref[.gc, , drop = FALSE])))
            .z1[!is.finite(.z1)] <- 0; .z2[!is.finite(.z2)] <- 0
            .vv <- apply(cbind(.z1, .z2), 1, var, na.rm = TRUE)
            .hv <- names(sort(.vv, decreasing = TRUE))[seq_len(min(2000L, length(.gc)))]
            .cc <- suppressWarnings(cor(.z1[.hv, , drop = FALSE], .z2[.hv, , drop = FALSE], use = "pairwise.complete.obs"))
            .mr  <- max(.cc, na.rm = TRUE); .med <- median(.cc, na.rm = TRUE); .mad <- mad(.cc, na.rm = TRUE)
            .thr <- min(if (is.finite(.mad) && .mad > 0) .med + 8 * .mad else 0.95, 0.95)
            .ns  <- sum(.cc >= .thr, na.rm = TRUE)
            message(sprintf("   [ARR-5] %s ↔ 학습셋: 최대 r=%.4f | 임계 %.4f | 초과 %d쌍 → %s",
                            gse, .mr, .thr, .ns, if (.ns > 0) "⛔ 환자 중복 의심" else "✅ 중복 없음"))
            arr_log <- rbind(arr_log, .row(gse, "QC", "train_overlap_maxr", round(.mr, 4),
                                           sprintf("임계 %.4f(med+8MAD, 상한 0.95) | 초과 %d쌍", .thr, .ns)))
            if (.ns > 0) { message(sprintf("   ⛔ [ARR-5] %s 검증 중단 — 학습셋과 환자 중복", gse)); next }
          } else arr_log <- rbind(arr_log, .row(gse, "QC", "train_overlap", NA_real_,
                                                sprintf("공통 유전자 %d < 500 — 누수 검사 불가", length(.gc))))
        }

        ## ★코호트 내 z-score★ 학습 스케일러 미사용
        .mu <- rowMeans(.EX, na.rm = TRUE); .sd <- apply(.EX, 1, sd, na.rm = TRUE)
        .sd[!is.finite(.sd) | .sd == 0] <- 1
        .z <- sweep(sweep(.EX, 1, .mu, "-"), 1, .sd, "/"); .z[!is.finite(.z)] <- 0
        .vr <- rank(-apply(.EX, 1, var, na.rm = TRUE)) / nrow(.EX)
        .n1 <- sum(.m$Group == .c1); .n2 <- sum(.m$Group == .c2)
        # [FIX-ARR-SKIPLOG 261017g] 실행 안 된 검정을 이유와 함께 남기고, 표본 라벨 판정표를 저장한다 (구: A2·C·D 가 조용히 건너뜀)
        .n_os <- sum(!is.na(.m$OS_Time) & .m$OS_Time > 0 & !is.na(.m$OS_Status) & .m$Group == .c_surv)   # [FIX-ARR-SURVGRP 261017j]
        .skip <- c(if (.n1 < 5 || .n2 < 5) sprintf("A2·D(군 비교) 미실행: %s %d · %s %d (각 5 이상 필요)", .c1, .n1, .c2, .n2),
                   if (.n_os < 20) sprintf("C·D(생존) 미실행: 생존 정보 있는 %s %d (20 이상 필요)", .c_surv, .n_os))
        .lab_at <- attributes(.lab(.r$pd))   # 생존 시간 · 상태로 실제 쓴 열 (FIX-ARR-SURV)
        message(sprintf("   [ARR %s] 생존 열: 시간 = %s · 상태 = %s%s · 생존 검정 대상군 = %s", gse, if (is.null(.lab_at$time_col)) NA else .lab_at$time_col,
                        if (is.null(.lab_at$status_col)) NA else .lab_at$status_col,
                        if (is.null(.clin_src)) "" else sprintf(" (series_matrix 에 없음 → 임상표 %s 에서 붙임)", .clin_src), .c_surv))
        if (length(.skip)) {
          message(sprintf("   [ARR %s] %s", gse, paste(.skip, collapse = " | ")))
          arr_log <- rbind(arr_log, .row(gse, "SKIP", "not_run", NA_real_, paste(.skip, collapse = " | ")))
        }
        tryCatch({
          .cx <- grep("title|characteristics|source", colnames(.r$pd), ignore.case = TRUE)
          .tx <- apply(.r$pd[, .cx, drop = FALSE], 1, function(z) paste(as.character(z), collapse = " | "))
          writexl::write_xlsx(data.frame(.m, Text = unname(.tx[match(.m$Sample, .r$pd$Sample)]), stringsAsFactors = FALSE),
                              file.path(.arr_dir, sprintf("ARR_label_audit_%s_%s.xlsx", gse, COHORT_PLAN$track)))
        }, error = function(e) message(sprintf("   [ARR %s] 라벨 판정표 저장 실패: %s", gse, conditionMessage(e))))

        for (sn in names(.gs)) {
          .g0 <- intersect(.gs[[sn]], rownames(.EX))
          if (length(.g0) < 3) { arr_log <- rbind(arr_log, .row(gse, "A", paste0(sn, "_coverage"),
                                                                length(.g0), "발견 3 미만 — 검정 불가")); next }
          ## A. 마커 정보량 — 순열검정 (분산 순위)
          .obs <- median(.vr[.g0], na.rm = TRUE)
          set.seed(123)   # [SEED] 결과 재현성 — 이 단계는 시드가 없어 앞단 코드가 바뀌면 값이 흔들렸다
          .prm <- replicate(500, median(.vr[sample(rownames(.EX), length(.g0))], na.rm = TRUE))
          arr_log <- rbind(arr_log, .row(gse, "A", paste0(sn, "_perm_P"), round(mean(.prm <= .obs), 4),
                                         sprintf("분산순위 중앙 %.4f | 발견 %d", .obs, length(.g0))))
          ## A2. 트랙 대비 AUC (복합 z 점수, 학습 방향 부호 반영)
          if (.n1 >= 5 && .n2 >= 5) {
            .sg <- rep(1, length(.g0))
            if (!is.null(.ref)) { .lf <- .ref$logFC[match(.g0, .ref$Gene)]; .sg <- ifelse(is.na(.lf) | .lf >= 0, 1, -1) }
            .sc <- colMeans(sweep(.z[.g0, , drop = FALSE], 1, .sg, "*"), na.rm = TRUE)
            .sel <- .m$Group %in% c(.c1, .c2)
            .au <- tryCatch(as.numeric(pROC::auc(pROC::roc(factor(.m$Group[.sel], levels = c(.c1, .c2)),
                                                            .sc[.sel], direction = "<", quiet = TRUE))), error = function(e) NA_real_)
            arr_log <- rbind(arr_log, .row(gse, "A2", paste0(sn, "_AUC_", .c1, "_vs_", .c2), round(.au, 4),
                                           sprintf("복합 z(방향 부호) | %s %d vs %s %d", .c1, .n1, .c2, .n2)))
          }
          ## C. 예후 층화 — 코호트 내 중위값 분할 (트랙의 Cox 군 · .c_surv)
          .ok <- !is.na(.m$OS_Time) & .m$OS_Time > 0 & !is.na(.m$OS_Status) & .m$Group == .c_surv   # [FIX-ARR-SURVGRP 261017j]
          if (sum(.ok) >= 20) {
            .w <- rep(1, length(.g0))
            if (!is.null(.ref) && "HR" %in% names(.ref)) {
              .hr <- .ref$HR[match(.g0, .ref$Gene)]; .w <- ifelse(is.na(.hr), 1, ifelse(.hr > 1, 1, -1)) }
            .rs <- colSums(sweep(.z[.g0, , drop = FALSE], 1, .w, "*"), na.rm = TRUE)
            .grp <- ifelse(.rs[.ok] >= median(.rs[.ok], na.rm = TRUE), "High", "Low")
            .sd2 <- tryCatch(survival::survdiff(survival::Surv(.m$OS_Time[.ok], .m$OS_Status[.ok]) ~ .grp),
                             error = function(e) NULL)
            .lp <- if (is.null(.sd2)) NA_real_ else 1 - pchisq(.sd2$chisq, length(.sd2$n) - 1)
            arr_log <- rbind(arr_log, .row(gse, "C", paste0(sn, "_logrank_P"), signif(.lp, 4),
                                           sprintf("n=%d 사건=%d | 가중=%s", sum(.ok), sum(.m$OS_Status[.ok] == 1, na.rm = TRUE),
                                                   if (!is.null(.ref) && "HR" %in% names(.ref)) "train_HR" else "unweighted")))
          }
        }

        ## D. ssGSEA 경로 (순위 기반 — 플랫폼 무관) · ★학습셋과 절대 비교 금지★
        if (requireNamespace("GSVA", quietly = TRUE) && sum(.m$Group == "Primary") >= 5) {
          .gsets <- list(
            Immune_myeloid  = c("CD68","CSF1R","AIF1","TYROBP","FCER1G","C1QA","C1QB","ITGAM"),
            Immune_lymphoid = c("CD2","CD3D","CD3E","CD8A","GZMA","PRF1","IL2RB","NKG7"),
            Proliferation   = c("MKI67","TOP2A","CCNB1","CDK1","PCNA","AURKA","BIRC5"),
            Hypoxia         = c("VEGFA","SLC2A1","CA9","ADM","NDRG1","P4HA1","PGK1"),
            Mesenchymal     = c("CHI3L1","CD44","TIMP1","SERPINE1","TNC","FN1"))
          .gsets <- lapply(.gsets, function(g) intersect(g, rownames(.EX)))
          .gsets <- .gsets[vapply(.gsets, length, 1L) >= 4]
          if (length(.gsets)) {
            .ss <- tryCatch(GSVA::gsva(GSVA::ssgseaParam(as.matrix(.EX), .gsets, normalize = TRUE)),
                            error = function(e) tryCatch(GSVA::gsva(as.matrix(.EX), .gsets, method = "ssgsea",
                                                                    ssgsea.norm = TRUE, verbose = FALSE),
                                                         error = function(e2) NULL))
            if (!is.null(.ss)) {
              for (.p in rownames(.ss)) {
                if (.n1 >= 5 && .n2 >= 5) {
                  .w2 <- suppressWarnings(wilcox.test(.ss[.p, .m$Group == .c2], .ss[.p, .m$Group == .c1]))
                  arr_log <- rbind(arr_log, .row(gse, "D", paste0(.p, "_", .c2, "vs", .c1, "_wilcoxP"),
                                                 signif(.w2$p.value, 4),
                                                 sprintf("ssGSEA | 중앙차 %.3f", median(.ss[.p, .m$Group == .c2]) -
                                                           median(.ss[.p, .m$Group == .c1]))))
                }
                .okv <- !is.na(.m$OS_Time) & .m$OS_Time > 0 & !is.na(.m$OS_Status) & .m$Group == .c_surv   # [FIX-ARR-SURVGRP 261017j]
                if (sum(.okv) >= 20) {
                  .cxp <- tryCatch(summary(survival::coxph(survival::Surv(.m$OS_Time[.okv], .m$OS_Status[.okv]) ~
                                                             .ss[.p, .okv]))$coefficients[1, ], error = function(e) NULL)
                  if (!is.null(.cxp))
                    arr_log <- rbind(arr_log, .row(gse, "D", paste0(.p, "_cox_HR"), round(.cxp["exp(coef)"], 4),
                                                   sprintf("P=%.4g | n=%d", .cxp["Pr(>|z|)"], sum(.okv))))
                }
              }
            }
          }
        }

        ## B. Δ 순위 재현 (트랙 대비 보유 코호트만) — Spearman 이 주 지표, 부호일치는 참조
        if (.n1 >= 5 && .n2 >= 5 && !is.null(.ref)) {
          .d <- rowMeans(.EX[, .m$Group == .c2, drop = FALSE], na.rm = TRUE) -
            rowMeans(.EX[, .m$Group == .c1, drop = FALSE], na.rm = TRUE)
          .cm <- intersect(names(.d), .ref$Gene)
          if (length(.cm) >= 100) {
            .dr <- .ref$logFC[match(.cm, .ref$Gene)]; .da <- .d[.cm]; .o2 <- is.finite(.dr) & is.finite(.da)
            arr_log <- rbind(arr_log,
                             .row(gse, "B", "spearman_delta", round(cor(.dr[.o2], .da[.o2], method = "spearman"), 4),
                                  sprintf("공통 %d 유전자 ★주 지표★", sum(.o2))),
                             .row(gse, "B", "sign_agree", round(mean(sign(.dr[.o2]) == sign(.da[.o2])), 4),
                                  "시뮬 기대 0.539 — 참조용"))
          }
        }
        .arr_keep[[gse]] <- list(meta = .m, n_gene = nrow(.EX), n_sample = ncol(.EX),
                                 marker_found = vapply(.gs, function(g) length(intersect(g, rownames(.EX))), 1L))
      }

      if (!is.null(arr_log)) {
        print(arr_log)
        writexl::write_xlsx(list(
          Array_RankOnly = arr_log,
          Method = data.frame(
            Item = c("층", "스케일 정책", "z-score", "사용 금지 지표", "주 지표", "근거 등급", "시뮬레이션 근거"),
            Detail = c("외부검증 2 (External_Test_2 / Array_RankOnly)",
                       "RMA log2 강도 유지. to_log2tpm 미적용",
                       "코호트 내부에서만. Frozen_Scaler 미사용",
                       "argmax · Kappa · 임계값 지표 · ComBat · BPWV 절대 점수",
                       "A 순열 P · A2 트랙 대비 AUC · B Spearman · C log-rank",
                       "EXPLORATORY — RNA-seq 확증 결과와 별도 보고",
                       "logFC r: RNA-seq 0.99 vs 어레이 0.71 | 부호 53.9% | 등가 14.8%→55.4%"),
            stringsAsFactors = FALSE)),
          file.path(.arr_dir, "ARR_Array_RankOnly.xlsx"))
        data.table::fwrite(arr_log, file.path(.arr_dir, "ARR_metrics.csv"))
        saveRDS(list(metrics = arr_log, cohorts = .arr_keep, track = COHORT_PLAN$track,
                     layer = "External_Test_2 / Array_RankOnly", time = Sys.time()),
                file.path(.arr_dir, "ARR_Array_RankOnly.rds"))
        for (.k in names(.arr_keep))
          data.table::fwrite(.arr_keep[[.k]]$meta, file.path(.arr_dir, sprintf("ARR_meta_%s.csv", .k)))
        message(sprintf("   ✅ [ARR] %d행 → %s", nrow(arr_log), .arr_dir))
      } else message("   ⚠️ [ARR] 산출 없음 — 코호트 로드 실패 또는 마커 미발견")
    }, error = function(e) message("   !! [ARR] 실패: ", e$message))
  } else message("   ℹ️ [ARR] ARRAY_CFG$run = FALSE — 어레이 검증 생략")

  # ══════════════════════════════════════════════════════════════════════════
  # [DB5 · DB3] 층별 보정본(배포 전용) · 동결 스케일러 배포 · 결과 CSV — 통합형 DB5/DB3 이식
  #   ★배포 전용★ 파이프라인 분석 경로는 이 산출물을 읽지 않는다.
  #   ★누수 없음★ 각 층 내부에서만 보정한다.
  # ══════════════════════════════════════════════════════════════════════════
  if (exists("DB_DIR")) tryCatch({
    message("\n--- 📦 [DB5 · DB3] 층별 보정본 · 결과 내보내기 ---")
    .Ei <- readRDS(file.path(DB_DIR[["int"]], "DB_Expr_ALLCOHORT_intersect_log2TPM.rds"))
    .Mi <- readRDS(file.path(DB_DIR[["int"]], "DB_Meta_ALLCOHORT.rds"))
    .layer_combat <- function(layer_name, samples) {
      .s <- intersect(samples, colnames(.Ei))
      if (length(.s) < 10) { message(sprintf("   [DB5] %s: 표본 %d < 10 → skip", layer_name, length(.s))); return(invisible(NULL)) }
      .Ex <- .Ei[, .s, drop = FALSE]; .mi <- match(.s, .Mi$Sample)
      .bt <- droplevels(factor(.Mi$Source[.mi])); .gp <- droplevels(factor(.Mi$Group[.mi]))
      .v <- apply(.Ex, 1, var, na.rm = TRUE); .Ex <- .Ex[is.finite(.v) & .v > 0, , drop = FALSE]
      .mode <- "raw"; .why <- ""; .Eo <- .Ex
      if (nlevels(.bt) < 2) .why <- "배치 1개 — ComBat 불가" else
      if (any(table(.bt) < 3)) .why <- "표본 3 미만 배치 존재" else {
        .bm <- model.matrix(~ 0 + .bt)
        .gm <- if (nlevels(.gp) >= 2) model.matrix(~ .gp)[, -1, drop = FALSE] else NULL
        .full <- !is.null(.gm) && qr(cbind(.bm, .gm))$rank == ncol(cbind(.bm, .gm))
        .mode <- if (.full) "ComBat_modGroup" else "ComBat_mod1"
        if (!.full) .why <- "Group×Batch 교란 — mod=~1 강등. ★생물신호 일부 소각 가능★"
        .Eo <- tryCatch(sva::ComBat(dat = as.matrix(.Ex), batch = .bt, mod = if (.full) .gm else NULL,
                                    par.prior = TRUE, prior.plots = FALSE),
                        error = function(e) { .mode <<- "raw"; .why <<- e$message; .Ex })
      }
      message(sprintf("   [DB5] %s: 배치 %d · 표본 %d · %s %s", layer_name, nlevels(.bt), ncol(.Eo), .mode, .why))
      .db_save_expr(.Eo, sprintf("DB_%s_%s", layer_name, .mode), DB_DIR[["lay"]])
      if (exists("FROZEN_SCALER")) {
        .gz <- intersect(rownames(.Eo), FROZEN_SCALER$genes)
        .Zf <- sweep(sweep(.Eo[.gz, , drop = FALSE], 1, FROZEN_SCALER$mu[.gz], "-"), 1, FROZEN_SCALER$sd[.gz], "/")
        .Zf[!is.finite(.Zf)] <- NA_real_
        .db_save_expr(.Zf, sprintf("DB_%s_zscore_frozen", layer_name), DB_DIR[["lay"]])
      }
      .meta <- .Mi[.mi, , drop = FALSE]; .meta$Processing <- .mode
      .db_save_tbl(.meta, sprintf("DB_%s_Metadata", layer_name), DB_DIR[["lay"]], note = list(
        Layer = layer_name, Processing = .mode, Reason = if (nchar(.why)) .why else "정상 처리",
        Scales = "log2TPM · ComBat(층 내부) · zscore_frozen(학습 기준)",
        Caution = "★층 내부 보정본★ 다른 층과 직접 비교하지 말 것"))
    }
    .layer_combat("L1_TRAIN",     .Mi$Sample[.Mi$Layer_DB == "L1_TRAIN"])
    .layer_combat("L3_EXTERNAL1", .Mi$Sample[.Mi$Layer_DB == "L3_EXTERNAL1"])
    if (exists("FROZEN_SCALER"))
      .db_save_tbl(data.frame(Gene = FROZEN_SCALER$genes, mu = round(FROZEN_SCALER$mu, 6), sd = round(FROZEN_SCALER$sd, 6)),
                   "DB_Frozen_Scaler", DB_DIR[["dict"]], note = list(
                     Purpose = "학습셋 유전자별 평균·표준편차 — frozen z 재현에 필요",
                     Formula = "z = (log2TPM - mu) / sd",
                     Source  = FROZEN_SCALER$src))
    .res <- list(Locked_Validation = if (exists("locked_validation_results")) locked_validation_results,
                 Scaling_Ablation  = if (exists("locked_scaling_ablation")) locked_scaling_ablation,
                 DB_Only_Cohorts   = if (exists("locked_db_only")) locked_db_only,
                 Locked_Missing    = if (exists("locked_missing_log")) locked_missing_log,
                 Array_RankOnly    = if (exists("arr_log")) arr_log)
    .n <- 0L
    for (.k in names(.res)) if (is.data.frame(.res[[.k]]) && nrow(.res[[.k]])) {
      .db_save_tbl(.res[[.k]], paste0("RES_", COHORT_PLAN$track, "_", .k),
                   if (.k == "Array_RankOnly") DB_DIR[["arr"]] else DB_DIR[["res"]]); .n <- .n + 1L }
    message(sprintf("   ✅ [DB3] 결과 %d개 → %s", .n, DB_DIR[["res"]]))
  }, error = function(e) message("   !! [DB5 · DB3] 실패: ", e$message))
  
  message("\n✅✅ [Ultimate Script 5] Completed with TRAIN-locked GEO validation! ✅✅")
  
  # =======================================================================================
  # === [긴급 추가] 최종 확정된 1차/2차 ML 프레임워크 ROC 및 혼동행렬 시각화 자동화 ===
  # =======================================================================================
  tryCatch({
    message("\n-> Generating Final Framework ROC & Confusion Matrix Plots for PPT...")
    
    # 그림이 저장될 폴더 생성
    plot_out_dir <- file.path(eval_final_dir, "Final_Pipeline_Plots_for_PPT")
    dir.create(plot_out_dir, showWarnings=FALSE)
    
    if(exists("locked_prediction_log") && nrow(locked_prediction_log) > 0) {
      for(c_id in unique(locked_prediction_log$Cohort)) {
        sub_log <- locked_prediction_log %>% filter(Cohort == c_id)
        if(nrow(sub_log) < 5) next
        
        # 실제값(Reference) factor 변환
        actual_class <- factor(sub_log$Truth, levels=c("Control", "Case"))
        
        # ---------------------------------------------------------
        # 1. 1차 ML (최종 확정 앙상블) 시각화
        # ---------------------------------------------------------
        roc_1st <- pROC::roc(actual_class, sub_log$Score_1st_ML_Locked, quiet=TRUE)
        p_roc_1st <- pROC::ggroc(roc_1st, colour="#FF7F00", size=1.5) +
          geom_abline(slope=1, intercept=1, linetype="dashed", color="grey50") +
          theme_bw() + labs(title=paste("1st ML Ensemble ROC -", c_id), x="1 - Specificity", y="Sensitivity") +
          annotate("text", x=0.25, y=0.25, label=sprintf("AUC: %.3f", pROC::auc(roc_1st)), color="#FF7F00", size=6, fontface="bold") +
          theme(plot.title=element_text(face="bold"))
        ggsave(file.path(plot_out_dir, paste0("ROC_1st_ML_", c_id, ".jpg")), p_roc_1st, width=6, height=6, dpi=300)
        
        cm_1st <- caret::confusionMatrix(factor(sub_log$Pred_1st_ML_Locked, levels=c("Control", "Case")), actual_class)
        cm_df_1st <- as.data.frame(cm_1st$table)
        p_cm_1st <- ggplot(cm_df_1st, aes(x=Reference, y=Prediction, fill=Freq)) + geom_tile(color="white", linewidth=1) +
          geom_text(aes(label=Freq), vjust=0.5, fontface="bold", size=8) + scale_fill_gradient(low="#F4FAFE", high="#FF7F00") +
          theme_minimal() + labs(title=paste("1st ML Confusion Matrix -", c_id), x="Actual Class", y="Predicted Class") + 
          theme(legend.position="none", plot.title=element_text(face="bold"))
        ggsave(file.path(plot_out_dir, paste0("CM_1st_ML_", c_id, ".jpg")), p_cm_1st, width=6, height=5, dpi=300)
        
        # ---------------------------------------------------------
        # 2. 2차 ML (최종 확정 BPWV 프레임워크) 시각화
        # ---------------------------------------------------------
        roc_2nd <- pROC::roc(actual_class, sub_log$Score_2nd_BPWV_Locked, quiet=TRUE)
        p_roc_2nd <- pROC::ggroc(roc_2nd, colour="#E41A1C", size=1.5) +
          geom_abline(slope=1, intercept=1, linetype="dashed", color="grey50") +
          theme_bw() + labs(title=paste("2nd tier top-20 ROC -", c_id), x="1 - Specificity", y="Sensitivity") +
          annotate("text", x=0.25, y=0.25, label=sprintf("AUC: %.3f", pROC::auc(roc_2nd)), color="#E41A1C", size=6, fontface="bold") +
          theme(plot.title=element_text(face="bold"))
        ggsave(file.path(plot_out_dir, paste0("ROC_2nd_BPWV_", c_id, ".jpg")), p_roc_2nd, width=6, height=6, dpi=300)
        
        cm_2nd <- caret::confusionMatrix(factor(sub_log$Pred_2nd_BPWV_Locked, levels=c("Control", "Case")), actual_class)
        cm_df_2nd <- as.data.frame(cm_2nd$table)
        p_cm_2nd <- ggplot(cm_df_2nd, aes(x=Reference, y=Prediction, fill=Freq)) + geom_tile(color="white", linewidth=1) +
          geom_text(aes(label=Freq), vjust=0.5, fontface="bold", size=8) + scale_fill_gradient(low="#F4FAFE", high="#E41A1C") +
          theme_minimal() + labs(title=paste("2nd tier top-20 Confusion Matrix -", c_id), x="Actual Class", y="Predicted Class") + 
          theme(legend.position="none", plot.title=element_text(face="bold"))
        ggsave(file.path(plot_out_dir, paste0("CM_2nd_BPWV_", c_id, ".jpg")), p_cm_2nd, width=6, height=5, dpi=300)
      }
      message("✅ [성공] 최종 확정된 1차/2차 ML 프레임워크의 ROC 커브와 혼동행렬 이미지를 저장했습니다!")
    }
  }, error=function(e) message("!! Plot Error: ", e$message))
  # =======================================================================================
  
  
  message("\n✅✅ [Ultimate Script 5] Fully Synced, Tie-Breaker & Multi-Metric Evaluation Finished!")
  
  
  ### ======================================================================================= ###
  ### Script 10: Final Marker Enrichment - v2.1 (Minimal Patch: ML Elite Mode)
  ### [목적] Script 5의 2차 ML(BPWV) 마스터 랭킹 유전자만을 대상으로 집중 기능 분석
  ### [최소수정] 1,000개 로드 및 Cox 중복 계산 삭제 -> Script 5의 최종 결과 직접 로드
  ### ======================================================================================= ###
  
  message("--- 🎯 [Script 10 v2.1] ML Elite Targeted Marker Enrichment ---")
  
  # --- 0. 라이브러리 로드 ---
  suppressMessages({
    if (!requireNamespace("BiocManager", quietly = TRUE)) install.packages("BiocManager")
    bioc_pkgs <- c("clusterProfiler", "enrichplot", "org.Hs.eg.db", "DOSE", 
                   "ReactomePA", "pathview")
    for(p in bioc_pkgs) {
      if (!requireNamespace(p, quietly = TRUE)) BiocManager::install(p, update = FALSE, ask = FALSE)
    }
    
    library(tidyverse); library(data.table); library(writexl); library(readxl)
    library(survival); library(pheatmap); library(RColorBrewer)
    library(clusterProfiler); library(enrichplot); library(org.Hs.eg.db)
    library(DOSE); library(ReactomePA); library(pathview)
    library(ggplot2); library(ggnewscale)
  })
  
  # --- 1. 설정 및 경로 ---
  # [FIX-PATH] P-12 가 data_dir 에 암종 폴더를 추가했으므로 root_dir 도 맞춘다. #   Part 1 저장 경로: main_output_dir / COHORT_PLAN$cancer / 0_Base_Data 
  root_dir <- "D:/Combined_Analysis_Results_v26_Normal-Recurrence DEG-ML(NR개량r)" 
  track_name <- if(exists("curr_set")) paste0("01_DEG_POOL_", curr_set) else "01_DEG_POOL"
  current_path <- file.path(root_dir, paste0("Result_", track_name))
  data_dir <- file.path(root_dir, "0_Base_Data")
  adv_dir <- file.path(current_path, "13_Ultimate_Advanced_Analysis")
  tourn_dir <- file.path(adv_dir, "3_ML_Tournament") # Script 5 결과 경로 추가
  
  # 결과 저장 폴더
  final_enr_dir <- file.path(adv_dir, "10_Final_Marker_Enrichment_Elite")
  dir_summary  <- file.path(final_enr_dir, "0_Summary")
  dir_diag     <- file.path(final_enr_dir, "1_Diagnostic_Plots")
  dir_ora_all  <- file.path(final_enr_dir, "2_ORA_All_Clean")
  dir_ora_up   <- file.path(final_enr_dir, "3_ORA_Upregulated")
  dir_ora_down <- file.path(final_enr_dir, "4_ORA_Downregulated")
  dir_pathview <- file.path(final_enr_dir, "5_Pathview_GBM_Maps")
  
  invisible(lapply(list(dir_summary, dir_diag, dir_ora_all, dir_ora_up, 
                        dir_ora_down, dir_pathview),
                   dir.create, showWarnings = FALSE, recursive = TRUE))
  
  # --- 2. 데이터 로드 ---
  message("\n-> Loading TRAINING Meta & Expression Data (Elite Mode)...")
  
  deg_file <- file.path(current_path, "1_DEG_Volcano", "DEG_Results.tsv")
  if(!file.exists(deg_file)) stop("!! DEG_Results.tsv not found.")
  deg_res <- fread(deg_file) %>% as.data.frame()
  
  meta <- if(exists("curr_set")) readRDS(file.path(data_dir, paste0("Combined_Meta_", curr_set, ".rds"))) else readRDS(file.path(data_dir, "Combined_Meta_TRAIN.rds"))
  expr <- if(exists("curr_set")) readRDS(file.path(data_dir, paste0("Combined_Expr_", curr_set, ".rds"))) else readRDS(file.path(data_dir, "Combined_Expr_TRAIN.rds"))
  if(!"Sample" %in% colnames(meta)) {
    if("Sample_ID" %in% colnames(meta)) meta <- meta %>% dplyr::rename(Sample = Sample_ID)
    else meta <- meta %>% rownames_to_column("Sample")
  }
  meta$Sample <- gsub("\\.", "-", meta$Sample)
  colnames(expr) <- gsub("\\.", "-", colnames(expr))
  
  
  # ============================================================================ #
  # 🚨 [최소수정 블록] 1,000개 로드(Part 3) 및 Cox 계산(Part 4) 삭제
  # -> Script 5에서 계산 완료된 파일들을 즉시 로드하여 원본 변수명에 매핑
  # ============================================================================ #
  message("\n-> Loading Pre-calculated Gatekeeper & Master Ranking from Script 5...")
  
  master_file <- file.path(tourn_dir, "00_FINAL_META_MASTER_RANKING.xlsx")
  gatekeeper_file <- file.path(tourn_dir, "Final_Consensus_Biomarkers_Flagged.xlsx")
  
  if(!file.exists(master_file) || !file.exists(gatekeeper_file)) {
    stop("!! ERROR: Script 5 deliverables not found.")
  }
  
  # 1. 2차 ML 마스터 랭킹 로드 (최종 통과자)
  master_ranking <- readxl::read_excel(master_file) %>% arrange(desc(Final_Master_Score))
  
  # 2. Paradox 판별 기록 로드 (진단 플롯 호환성 유지용)
  raw_surv <- readxl::read_excel(gatekeeper_file, sheet="Raw_Survival_Check")
  
  # 원본 코드의 paradox_df 구조 복원
  paradox_df <- raw_surv %>%
    mutate(Direction = ifelse(logFC > 0, "UP", "DOWN"),
           Filter_Status = ifelse(Is_Paradox, "Paradox_Detected", "Paradox_Clean"))
  
  # --- 5. Clean 집합 분리 및 상세 카테고리 추가 (수정 완료) ---
  # 1) 전체 풀(paradox_df)에 대해 상세 탈락 사유(Filter_Detail) 태그 추가 및 카운트
  .gk_pass <- paradox_df$Gene %in% master_ranking$Gene   # [FIX-S10-COUNT 개량6] 실제 통과 = 마스터 랭킹에 있는 유전자
  n_paradox <- sum(paradox_df$Is_Paradox %in% TRUE & !.gk_pass)
  n_not_sig <- sum(paradox_df$Is_Sig %in% FALSE & paradox_df$Is_Paradox %in% FALSE & !.gk_pass)
  total_dropped <- sum(!.gk_pass)
  n_kept_flag <- sum(.gk_pass & (paradox_df$Is_Paradox %in% TRUE | paradox_df$Is_Sig %in% FALSE))   # RELAXED·DISABLED 에서 표시가 있어도 통과한 수
  
  paradox_df <- paradox_df %>%
    mutate(Filter_Detail = case_when(
      Gene %in% master_ranking$Gene & (Is_Paradox %in% TRUE | Is_Sig %in% FALSE) ~ "Kept_Relaxed_Gate",   # [FIX-S10-COUNT]
      Is_Paradox == TRUE ~ "Paradox_Detected",
      Is_Sig == FALSE & Is_Paradox == FALSE ~ "Low_Significance",
      !Gene %in% master_ranking$Gene ~ "Dropped_Other",   # [FIX-S10-COUNT]
      TRUE ~ "Clean_Pass"
    ))
  
  # 2) 원본 변수명 유지: master_ranking 기반으로 Clean 집합 분리
  clean_all <- master_ranking %>%
    mutate(Direction = ifelse(logFC > 0, "UP", "DOWN")) # logFC 기반 방향성 추가
  
  clean_up   <- clean_all %>% filter(Direction == "UP")
  clean_down <- clean_all %>% filter(Direction == "DOWN")
  
  # 3) 콘솔 메시지 출력 (수정됨)
  message(sprintf("\n   === Elite Filter Result ==="))
  message(sprintf("   Input ML Winners   : %d", nrow(paradox_df)))
  message(sprintf("   Clean-Pass TOTAL   : %d (%.1f%%)", nrow(clean_all), 100 * nrow(clean_all) / nrow(paradox_df)))
  message(sprintf("   -> UP Clean        : %d", nrow(clean_up)))
  message(sprintf("   -> DOWN Clean      : %d", nrow(clean_down)))
  message(sprintf("   Total Dropped      : %d (Paradox: %d, Low-Sig: %d)", total_dropped, n_paradox, n_not_sig))
  message(sprintf("   Kept (relaxed gate): %d (Gatekeeper 가 RELAXED·DISABLED 일 때 표시가 있어도 통과한 수)", n_kept_flag))   # [FIX-S10-COUNT]
  
  # 4) Summary 엑셀 저장 (형식 유지 + Low_Significance 추가 완료)
  write_xlsx(list(
    "00_Paradox_Full_Report" = paradox_df %>% arrange(P_Value),
    "01_Clean_All"           = clean_all %>% arrange(desc(Final_Master_Score)),
    "02_Clean_UP"            = clean_up %>% arrange(desc(Final_Master_Score)),
    "03_Clean_DOWN"          = clean_down %>% arrange(desc(Final_Master_Score)),
    "04_Paradox_Detected"    = paradox_df %>% filter(Filter_Detail == "Paradox_Detected") %>% arrange(P_Value),
    "05_Low_Significance"    = paradox_df %>% filter(Filter_Detail == "Low_Significance") %>% arrange(P_Value),
    "06_Filter_Summary"      = data.frame(
      Metric = c("Input ML Winners", "Clean Pass (ALL)", "Clean UP", "Clean DOWN", 
                 "Total Dropped", " -> by Paradox", " -> by Low Sig (P>=0.05)", "Clean Survival Rate (%)", "Kept despite flag (relaxed gate)"),
      Count  = c(nrow(paradox_df), nrow(clean_all), nrow(clean_up), nrow(clean_down), 
                 total_dropped, n_paradox, n_not_sig, round(100 * nrow(clean_all) / nrow(paradox_df), 2), n_kept_flag)
    )
  ), file.path(dir_summary, "00_Elite_Filter_Report.xlsx"))
  
  # ============================================================================ #
  # Part D. 진단 플롯 3종 (Volcano / Heatmap / Distribution Barplot)
  # [참고] 아래 시각화 코드는 원본 그대로 구동되며, 대상만 Elite 마커로 자동 전환됨
  # ============================================================================ #
  message("\n>>> 🎨 Generating Diagnostic Plots...")
  
  # --- [PATCH] 탈락 사유별 카운트 사전 계산 ---
  .gk_pass <- paradox_df$Gene %in% master_ranking$Gene   # [FIX-S10-COUNT 개량6] 실제 통과 = 마스터 랭킹에 있는 유전자
  n_paradox <- sum(paradox_df$Is_Paradox %in% TRUE & !.gk_pass)
  n_not_sig <- sum(paradox_df$Is_Sig %in% FALSE & paradox_df$Is_Paradox %in% FALSE & !.gk_pass)
  total_dropped <- sum(!.gk_pass)
  n_kept_flag <- sum(.gk_pass & (paradox_df$Is_Paradox %in% TRUE | paradox_df$Is_Sig %in% FALSE))   # RELAXED·DISABLED 에서 표시가 있어도 통과한 수
  
  # paradox_df에 3분할 상세 카테고리 추가 (Barplot 및 Volcano 색상용)
  paradox_df <- paradox_df %>%
    mutate(Filter_Detail = case_when(
      Gene %in% master_ranking$Gene & (Is_Paradox %in% TRUE | Is_Sig %in% FALSE) ~ "Kept_Relaxed_Gate",   # [FIX-S10-COUNT]
      Is_Paradox == TRUE ~ "Paradox_Detected",
      Is_Sig == FALSE & Is_Paradox == FALSE ~ "Low_Significance",
      !Gene %in% master_ranking$Gene ~ "Dropped_Other",   # [FIX-S10-COUNT]
      TRUE ~ "Clean_Pass"
    ))
  
  # ---- D-1. Volcano Plot (Paradox-Clean 버전) ----
  message("   [1/3] Volcano Plot with Paradox & Sig coloring...")
  
  deg_annot <- deg_res %>%
    left_join(paradox_df %>% dplyr::select(Gene, Filter_Detail, Is_Paradox), by = "Gene") %>%
    mutate(Plot_Status = case_when(
      is.na(Filter_Detail)                                ~ "Not in ML Pool",
      Filter_Detail == "Paradox_Detected"                 ~ "Paradox Detected",
      Filter_Detail == "Low_Significance"                 ~ "Low Significance", # P값 탈락자 추가
      Filter_Detail %in% c("Clean_Pass", "Kept_Relaxed_Gate") & logFC > 0 ~ "Clean UP",   # [FIX-S10-COUNT] 완화 통과도 최종 마커
      Filter_Detail %in% c("Clean_Pass", "Kept_Relaxed_Gate") & logFC < 0 ~ "Clean DOWN",
      TRUE                                                ~ "Not in ML Pool"
    )) %>%
    mutate(Plot_Status = factor(Plot_Status, 
                                levels = c("Clean UP", "Clean DOWN", 
                                           "Paradox Detected", "Low Significance", "Not in ML Pool")))
  
  color_map <- c("Clean UP"         = "#E41A1C",
                 "Clean DOWN"       = "#377EB8",
                 "Paradox Detected" = "#FF7F00",   # 주황색
                 "Low Significance" = "#984EA3",   # 보라색 (P값 탈락자)
                 "Not in ML Pool"   = "grey80")
  
  size_map <- c("Clean UP"         = 2.0,
                "Clean DOWN"       = 2.0,
                "Paradox Detected" = 1.6,
                "Low Significance" = 1.6,
                "Not in ML Pool"   = 0.8)
  
  alpha_map <- c("Clean UP"         = 0.85,
                 "Clean DOWN"       = 0.85,
                 "Paradox Detected" = 0.75,
                 "Low Significance" = 0.75,
                 "Not in ML Pool"   = 0.25)
  
  p_volcano <- ggplot() +
    geom_point(data = deg_annot %>% filter(Plot_Status == "Not in ML Pool"),
               aes(x = logFC, y = -log10(adj.P.Val), color = Plot_Status),
               size = size_map["Not in ML Pool"], alpha = alpha_map["Not in ML Pool"]) +
    geom_point(data = deg_annot %>% filter(Plot_Status == "Low Significance"),
               aes(x = logFC, y = -log10(adj.P.Val), color = Plot_Status),
               size = size_map["Low Significance"], alpha = alpha_map["Low Significance"]) +
    geom_point(data = deg_annot %>% filter(Plot_Status == "Paradox Detected"),
               aes(x = logFC, y = -log10(adj.P.Val), color = Plot_Status),
               size = size_map["Paradox Detected"], alpha = alpha_map["Paradox Detected"]) +
    geom_point(data = deg_annot %>% filter(Plot_Status == "Clean DOWN"),
               aes(x = logFC, y = -log10(adj.P.Val), color = Plot_Status),
               size = size_map["Clean DOWN"], alpha = alpha_map["Clean DOWN"]) +
    geom_point(data = deg_annot %>% filter(Plot_Status == "Clean UP"),
               aes(x = logFC, y = -log10(adj.P.Val), color = Plot_Status),
               size = size_map["Clean UP"], alpha = alpha_map["Clean UP"]) +
    scale_color_manual(values = color_map, drop = FALSE) +
    geom_vline(xintercept = c(-1, 1), linetype = "dashed", color = "black", linewidth = 0.3) +
    geom_hline(yintercept = -log10(0.05), linetype = "dashed", color = "black", linewidth = 0.3) +
    theme_bw() +
    labs(title = "Volcano Plot: Elite Paradox-Clean DEGs",
         # [수정] 7개의 변수를 모두 정확하게 매칭!
         subtitle = sprintf("Input ML Winners: %d → Clean: %d (UP=%d, DOWN=%d) | Dropped: %d (Paradox: %d, Low-Sig: %d) | Kept by relaxed gate: %d",
                            nrow(paradox_df), nrow(clean_all), nrow(clean_up), nrow(clean_down),
                            total_dropped, n_paradox, n_not_sig, n_kept_flag),
         x = "log2 Fold Change", y = "-log10(adj.P.Val)", color = "Status") +
    theme(plot.title    = element_text(face = "bold", size = 14),
          legend.position = "right")
  
  ggsave(file.path(dir_diag, "1_Volcano_Elite_Clean.pdf"), p_volcano, width = 10, height = 7)
  
  
  # ---- D-2. Heatmap Top 100 (ML Master Ranking 기반 원본 코드 유지) ----
  message("   [2/3] Heatmap of Top Paradox-Clean genes (Ordered by ML Rank)...")
  
  top_100_clean_ranked <- clean_all %>% head(100)
  heatmap_genes <- intersect(top_100_clean_ranked$Gene, rownames(expr))
  
  if(length(heatmap_genes) >= 3) {
    hm_gene_df <- top_100_clean_ranked %>% dplyr::select(Gene, Direction) %>% filter(Gene %in% heatmap_genes)
    
    target_groups <- intersect(c("Normal", "Primary", "Recurrence"), unique(meta$Group))
    hm_meta <- meta %>% filter(Group %in% target_groups) %>% arrange(factor(Group, levels = target_groups))
    hm_data <- expr[hm_gene_df$Gene, hm_meta$Sample]
    
    anno_col <- data.frame(Group = hm_meta$Group); rownames(anno_col) <- hm_meta$Sample
    anno_row <- data.frame(Direction = hm_gene_df$Direction); rownames(anno_row) <- hm_gene_df$Gene
    
    grp_colors <- c("Normal"="#4DAF4A", "Primary"="#377EB8", "Recurrence"="#E41A1C")
    anno_colors <- list(Group = grp_colors[target_groups], Direction = c("UP" = "#E41A1C", "DOWN" = "#377EB8"))
    
    pdf(file.path(dir_diag, "2_Heatmap_Elite_ML_Ranked.pdf"), width = 14, height = 10)
    pheatmap(hm_data, scale = "row", show_colnames = FALSE, show_rownames = length(heatmap_genes)<=80,
             cluster_cols = TRUE, cluster_rows = FALSE, 
             annotation_col = anno_col, annotation_row = anno_row, annotation_colors = anno_colors,
             color = colorRampPalette(c("navy", "white", "firebrick3"))(100),
             main = sprintf("Top Elite Paradox-Clean Markers (%d genes)", length(heatmap_genes)))
    dev.off()
  }
  
  
  # ---- D-3. Paradox Distribution Barplot ----
  message("   [3/3] Filter Distribution Summary Barplot...")
  
  # [수정] 새로 만든 3분할 카테고리(Filter_Detail)를 기준으로 그룹화
  paradox_summary <- paradox_df %>% 
    group_by(Direction, Filter_Detail) %>% summarise(Count = n(), .groups = "drop")
  
  p_bar <- ggplot(paradox_summary, aes(x = Direction, y = Count, fill = Filter_Detail)) +
    geom_bar(stat = "identity", position = "dodge", color = "black", linewidth = 0.3) +
    geom_text(aes(label = Count), position = position_dodge(0.9), vjust = -0.5, size = 4.5, fontface = "bold") +
    # [수정] 색상 3가지로 매칭 (통과=초록, 모순=빨강, P값탈락=파랑)
    scale_fill_manual(values = c("Clean_Pass" = "#4DAF4A", 
                                 "Paradox_Detected" = "#E41A1C", 
                                 "Low_Significance" = "#377EB8", "Kept_Relaxed_Gate" = "#FFD92F", "Dropped_Other" = "grey60")) +
    theme_bw() +
    labs(title = "Gatekeeper Filter Detail Distribution",
         subtitle = sprintf("Total Dropped: %d (Paradox: %d, Low-Sig: %d) | Kept by relaxed gate: %d", total_dropped, n_paradox, n_not_sig, n_kept_flag),
         x = "DEG Direction (by logFC sign)", y = "Gene Count", fill = "Filter Status")
  
  ggsave(file.path(dir_diag, "3_Paradox_Distribution_Barplot.pdf"), p_bar, width = 8, height = 6)
  
  # ============================================================================ #
  # Part E. 시각화 헬퍼 함수
  # ============================================================================ #
  save_enrich_plots <- function(res, prefix, out_dir, n_show = 15, gene_fc = NULL) {
    if(is.null(res) || nrow(res) == 0) return()
    tryCatch({ res <- setReadable(res, OrgDb = org.Hs.eg.db, keyType = "ENTREZID") }, error = function(e) NULL)
    
    plot_dir <- file.path(out_dir, prefix)
    dir.create(plot_dir, showWarnings = FALSE, recursive = TRUE)
    try({ write_xlsx(as.data.frame(res), file.path(plot_dir, paste0(prefix, "_Results.xlsx"))) }, silent = TRUE)
    
    try({
      p_dot <- dotplot(res, showCategory = n_show) + ggtitle(paste(prefix, "Dotplot"))
      ggsave(file.path(plot_dir, "1_Dotplot.pdf"), p_dot, width = 10, height = 8)
    }, silent = TRUE)
    
    try({
      p_cnet <- if(!is.null(gene_fc)) cnetplot(res, foldChange = gene_fc, showCategory = 5) else cnetplot(res, showCategory = 5)
      ggsave(file.path(plot_dir, "3_Cnetplot.pdf"), p_cnet + ggtitle(paste(prefix, "Network")), width = 12, height = 10)
    }, silent = TRUE)
  }
  
  # ============================================================================ #
  # Part F & G. ORA 실행 (원본 로직 그대로 유지)
  # ============================================================================ #
  universe_ids <- deg_res %>% 
    mutate(Entrez = mapIds(org.Hs.eg.db, keys = Gene, column = "ENTREZID", keytype = "SYMBOL", multiVals = "first")) %>%
    filter(!is.na(Entrez)) %>% pull(Entrez) %>% unique()
  
  gene_fc_all <- clean_all$logFC; names(gene_fc_all) <- clean_all$Gene
  
  map_to_entrez <- function(genes) {
    if(length(genes) == 0) return(character(0))
    tryCatch({ bitr(genes, fromType = "SYMBOL", toType = "ENTREZID", OrgDb = org.Hs.eg.db) %>% distinct(SYMBOL, .keep_all = TRUE) %>% pull(ENTREZID) }, error=function(e) character(0))
  }
  
  run_full_ora <- function(entrez_ids, out_dir, label) {
    message(sprintf("\n>>> 🧬 ORA for [ %s ] (n=%d Entrez)", label, length(entrez_ids)))
    if(length(entrez_ids) < 3) return()
    
    try({ r <- enrichGO(gene = entrez_ids, universe = universe_ids, OrgDb = org.Hs.eg.db, ont = "BP", pvalueCutoff = 0.05); save_enrich_plots(r, "GO_BP", out_dir, gene_fc_all) }, silent=T)
    try({ r <- enrichKEGG(gene = entrez_ids, universe = universe_ids, organism = "hsa", pvalueCutoff = 0.05); save_enrich_plots(r, "KEGG", out_dir, gene_fc_all) }, silent=T)
    try({ r <- enrichPathway(gene = entrez_ids, organism = "human", pvalueCutoff = 0.05); save_enrich_plots(r, "Reactome", out_dir, gene_fc_all) }, silent=T)
  }
  
  ids_all  <- map_to_entrez(clean_all$Gene)
  ids_up   <- map_to_entrez(clean_up$Gene)
  ids_down <- map_to_entrez(clean_down$Gene)
  
  run_full_ora(ids_all,  dir_ora_all,  "ALL Paradox-Clean")
  run_full_ora(ids_up,   dir_ora_up,   "UP Paradox-Clean")
  run_full_ora(ids_down, dir_ora_down, "DOWN Paradox-Clean")
  
  # ============================================================================ #
  # Part H. Pathview (원본 유지)
  # ============================================================================ #
  message("\n>>> 🗺️ Generating KEGG Pathview Maps...")
  
  pv_df <- clean_all %>% 
    mutate(Entrez = mapIds(org.Hs.eg.db, keys = Gene, column = "ENTREZID", keytype = "SYMBOL", multiVals = "first")) %>%
    filter(!is.na(Entrez)) %>% distinct(Entrez, .keep_all = TRUE)
  gene_data_pv <- pv_df$logFC; names(gene_data_pv) <- pv_df$Entrez
  
  gbm_essential_pw <- c("hsa05214", "hsa04110", "hsa04151", "hsa04115", "hsa04510", "hsa05200", "hsa04060", "hsa04210")
  
  top_kegg_ids <- character(0)
  try({ top_kegg_ids <- read_excel(file.path(dir_ora_all, "KEGG", "KEGG_Results.xlsx")) %>% arrange(p.adjust) %>% head(5) %>% pull(ID) }, silent=T)
  
  target_pathways <- unique(c(gbm_essential_pw, top_kegg_ids))
  
  old_wd <- getwd(); setwd(dir_pathview)
  for(pid in target_pathways) {
    try({
      pathview(gene.data = gene_data_pv, pathway.id = gsub("hsa", "", pid), species = "hsa",
               limit = list(gene = max(abs(gene_data_pv), na.rm = TRUE), cpd = 1),
               low = list(gene = "#2166AC"), mid = list(gene = "#F7F7F7"), high = list(gene = "#B2182B"),
               kegg.native = TRUE, out.suffix = "Paradox_Clean")
    }, silent=TRUE)
  }
  suppressWarnings({ file.remove(list.files(pattern = "\\.xml$|hsa\\d+\\.png$")) })
  setwd(old_wd)
  
  # ============================================================================ #
  # Part I. 통합 Summary (원본 유지)
  # ============================================================================ #
  message("\n>>> 📊 Compiling Final Summary...")
  
  summary_sheets <- list(
    "00_Run_Info"          = data.frame(Item="Script", Value="Script 10 v2.1 (Minimal Elite Patch)"),
    "01_Clean_All_Ranked"  = clean_all,
    "02_Clean_UP_Ranked"   = clean_up,
    "03_Clean_DOWN_Ranked" = clean_down
  )
  write_xlsx(summary_sheets, file.path(dir_summary, "01_Final_Enrichment_Summary.xlsx"))
  
  message("\n✅✅ [Script 10 v2.1 Complete] Minimal Patch Successfully Applied!")
  
  # 🚨 반드시 닫는 괄호를 추가해 주세요!
  
  
  ### ======================================================================================= ###
  ### [ULTIMATE FULL VERSION] Script 5.5: Post-ML Biological Insights (v28.0 - Synced Edition)
  ### [타겟] Normal vs Primary (D:/Combined_Analysis_Results_v26_Normal-Recurrence DEG-ML(NR개량r))
  ### [기능 1] ML 우승 앙상블 중요도 상위 100개 vs DEG Up/Down 상위 100개 비교 대조군 설정
  ### [기능 2] Transcription Factor (TF) 마스터 조절자 탐색 (TRRUST, ChEA, ENCODE) 풀루프
  ### [기능 3] 재창출 가능 약물(Drug) 탐색 (DSigDB, DrugMatrix) 풀루프
  ### [기능 4] Cytoscape 및 STRING DB용 네트워크 노드 속성 파일 자동 생성 풀루프
  ### ======================================================================================= ###
  
  message("--- 🔄 [Script 5.5 v28.0] Running Fully Expanded Biological Insights ---")
  
  # --- 0. 필수 라이브러리 로드 ---
  suppressMessages({ 
    if (!requireNamespace("enrichR", quietly = TRUE)) install.packages("enrichR")
    library(enrichR); library(writexl); library(tidyverse); library(data.table) 
  })
  
  # --- 1. 경로 설정 및 결과 폴더 생성 ---
  # [FIX-PATH] P-12 가 data_dir 에 암종 폴더를 추가했으므로 root_dir 도 맞춘다. #   Part 1 저장 경로: main_output_dir / COHORT_PLAN$cancer / 0_Base_Data 
  root_dir <- "D:/Combined_Analysis_Results_v26_Normal-Recurrence DEG-ML(NR개량r)"
  track_name <- if(exists("curr_set")) paste0("01_DEG_POOL_", curr_set) else "01_DEG_POOL"
  
  
  current_path <- file.path(root_dir, paste0("Result_", track_name))
  
  # 참조 및 저장 경로 설정
  insight_dir <- file.path(current_path, "12_Advanced_Biological_Insights")
  ml_eval_dir <- file.path(current_path, "13_Ultimate_Advanced_Analysis", "4_ML_Model_Evaluation")
  dir.create(insight_dir, showWarnings = FALSE)
  
  # --- 2. 분석 대상 3대 그룹 데이터 로드 (Grand Master 중심 동기화) ---
  message("-> Synchronizing Grand Master Importance Winners and Top DEGs...")
  
  # (A)  [PATCH 3-2] Meta-Master 앙상블 중요도 로드
  master_file <- file.path(root_dir, paste0("Result_", track_name), "13_Ultimate_Advanced_Analysis", "3_ML_Tournament", "00_FINAL_META_MASTER_RANKING.xlsx")
  
  if(!file.exists(master_file)) stop("!!! [CRITICAL] Master Ranking file not found. Run Script 5 Meta-Voting first.")
  
  library(readxl)
  ml_imp_df <- read_xlsx(master_file) %>% arrange(desc(Final_Master_Score))
  ml_targets_top100 <- ml_imp_df %>% head(100) %>% pull(Gene) # 마스터 점수 기반 Top 100 추출
  
  # (B) DEG 결과 로드 (비교 대조군 생성용)
  deg_file <- file.path(current_path, "1_DEG_Volcano", "DEG_Results.tsv")
  deg_res <- fread(deg_file)
  up_deg_top100 <- deg_res %>% filter(Significance=="Upregulated") %>% arrange(adj.P.Val) %>% head(100) %>% pull(Gene)
  down_deg_top100 <- deg_res %>% filter(Significance=="Downregulated") %>% arrange(adj.P.Val) %>% head(100) %>% pull(Gene)
  
  # (C) 3대 타겟 그룹 리스트화
  target_groups <- list(
    "1_Grand_Master_Champion_Top100" = ml_targets_top100,
    "2_Top100_Upregulated_DEGs"  = up_deg_top100,
    "3_Top100_Downregulated_DEGs" = down_deg_top100
  )
  
  # --- 3. [Main Loop] 그룹별 생물학적 지식 역추적 분석 (축약 없음) ---
  for(grp_name in names(target_groups)) {
    message(paste0("\n========================================================"))
    message(paste0("▶ Processing Insights for Group: [ ", grp_name, " ]"))
    message(paste0("========================================================"))
    
    target_genes <- target_groups[[grp_name]]
    sub_dir <- file.path(insight_dir, grp_name)
    dir.create(sub_dir, showWarnings = FALSE)
    
    if(length(target_genes) < 3) {
      message("   !! Not enough genes in this group. Skipping.")
      next
    }
    
    # -------------------------------------------------------------------------
    # [Module A] Transcription Factor (TF) Master Regulators (EnrichR)
    # -------------------------------------------------------------------------
    message("   ... A. Running Transcription Factor (TF) Analysis ...")
    try({
      setEnrichrSite("Enrichr")
      dbs_tf <- c("TRRUST_Transcription_Factors_2019", "ChEA_2016", "ENCODE_TF_ChIP-seq_2015")
      enriched_tf <- enrichr(target_genes, dbs_tf)
      
      # 각 DB 결과를 통합하고 출처(DB명)를 명시
      # [FIX-ENRICHR-TYPE] Module B 와 동일 방어 (0행 → logical 컬럼 반환 문제)
      .db_label <- c("TRRUST_Transcription_Factors_2019" = "TRRUST",
                     "ChEA_2016"                         = "ChEA",
                     "ENCODE_TF_ChIP-seq_2015"           = "ENCODE")
      .req_cols <- c("Term", "Overlap", "P.value", "Adjusted.P.value", "Genes")
      tf_list <- list()
      for (nm in dbs_tf) {
        d <- enriched_tf[[nm]]
        if (is.null(d) || !is.data.frame(d) || nrow(d) == 0) next
        if (!all(.req_cols %in% colnames(d)))               next
        d <- d[, .req_cols, drop = FALSE]
        d$Term             <- as.character(d$Term)
        d$Overlap          <- as.character(d$Overlap)
        d$Genes            <- as.character(d$Genes)
        d$P.value          <- as.numeric(d$P.value)
        d$Adjusted.P.value <- as.numeric(d$Adjusted.P.value)
        d$DB               <- unname(.db_label[nm])
        tf_list[[nm]]      <- d
      }
      
      tf_merged <- if (length(tf_list) == 0) {
        data.frame(Term = character(), Overlap = character(),
                   P.value = numeric(), Adjusted.P.value = numeric(),
                   Genes = character(), DB = character(), stringsAsFactors = FALSE)
      } else {
        dplyr::bind_rows(tf_list) %>%
          filter(Adjusted.P.value < 0.05) %>%
          arrange(Adjusted.P.value) %>%
          dplyr::select(Term, Overlap, P.value, Adjusted.P.value, Genes, DB)
      }
      
      if(nrow(tf_merged) > 0) {
        write_xlsx(list("TF_Regulators" = tf_merged), file.path(sub_dir, "1_Transcription_Factors.xlsx"))
        message(paste("      ✅ TF Results Saved (", nrow(tf_merged), "significant terms)."))
      } else {
        message("      >> No significant TF regulators found.")
      }
    }, silent=FALSE)
    
    # -------------------------------------------------------------------------
    # [Module B] Candidate Drug Interactions (EnrichR)
    # -------------------------------------------------------------------------
    message("   ... B. Running Drug-Gene Interaction Analysis ...")
    try({
      dbs_drug <- c("DSigDB", "DrugMatrix")
      enriched_drug <- enrichr(target_genes, dbs_drug)
      
      # [FIX-ENRICHR-TYPE] enrichR 은 결과 0행일 때 모든 컬럼을 logical(NA) 로 반환한다.
      #   !is.null() 로는 걸러지지 않아 bind_rows 에서 character vs logical 충돌 발생.
      #   → 0행/컬럼누락 프레임을 버리고 남은 것만 타입을 강제한다.
      .req_cols <- c("Term", "Overlap", "P.value", "Adjusted.P.value", "Genes")
      drug_list <- list()
      for (nm in dbs_drug) {
        d <- enriched_drug[[nm]]
        if (is.null(d) || !is.data.frame(d) || nrow(d) == 0) next
        if (!all(.req_cols %in% colnames(d)))               next
        d <- d[, .req_cols, drop = FALSE]
        d$Term             <- as.character(d$Term)
        d$Overlap          <- as.character(d$Overlap)
        d$Genes            <- as.character(d$Genes)
        d$P.value          <- as.numeric(d$P.value)
        d$Adjusted.P.value <- as.numeric(d$Adjusted.P.value)
        d$DB               <- nm
        drug_list[[nm]]    <- d
      }
      
      drug_merged <- if (length(drug_list) == 0) {
        data.frame(Drug_Term = character(), Overlap = character(),
                   P.value = numeric(), Adjusted.P.value = numeric(),
                   Genes = character(), DB = character(), stringsAsFactors = FALSE)
      } else {
        dplyr::bind_rows(drug_list) %>%
          filter(Adjusted.P.value < 0.05) %>%
          arrange(Adjusted.P.value) %>%
          dplyr::select(Drug_Term = Term, Overlap, P.value, Adjusted.P.value, Genes, DB)
      }
      
      if(nrow(drug_merged) > 0) {
        write_xlsx(list("Drug_Interactions" = drug_merged), file.path(sub_dir, "2_Potential_Drugs.xlsx"))
        message(paste("      ✅ Drug Results Saved (", nrow(drug_merged), "significant drugs)."))
      } else {
        message("      >> No significant drug interactions found.")
      }
    }, silent=FALSE)
    
    # -------------------------------------------------------------------------
    # [Module C] Cytoscape & STRING DB Input Export
    # -------------------------------------------------------------------------
    message("   ... C. Generating Cytoscape & STRING Network Attributes ...")
    try({
      # ML 그룹의 유전자라도 발현량 정보(LogFC)는 원본 DEG 결과에서 가져와서 매핑합니다.
      ppi_attr <- deg_res %>% 
        filter(Gene %in% target_genes) %>%
        dplyr::select(Gene, logFC, adj.P.Val, Significance) %>%
        mutate(Node_Color = ifelse(logFC > 0, "Red", "Blue"),  # 시각화용 노드 색상 (UP=Red, DOWN=Blue)
               Node_Size = abs(logFC) * 10)                    # 시각화용 노드 크기 (발현차 절댓값 비례)
      
      # Cytoscape 속성 파일 (TSV 형식)
      write.table(ppi_attr, file.path(sub_dir, "3_Cytoscape_Node_Attributes.txt"), sep="\t", quote=FALSE, row.names=FALSE)
      
      # STRING DB 검색용 순수 유전자 리스트 (TXT 형식)
      writeLines(target_genes, file.path(sub_dir, "3_Gene_List_for_STRING_DB.txt"))
      
      message("      ✅ Network Input Files Ready.")
    }, silent=FALSE)
  }
  
  message("\n✅✅ [Script 5.5] Post-ML Biological Insights Completely Extracted & Synced!")
  
  ### ======================================================================================= ###
  ### [NEW] Script 5.6: Single-Gene Correlation GSEA (Guilt-by-Association) - v1.0
  ### [기능] ML 최상위 마커(ncRNA 등)의 기능 유추를 위해 전사체 전체 상관계수 기반 GSEA 수행
  ### [출력] 상관계수 랭킹 엑셀, GSEA Running Score, Ridgeplot, 상관관계 Top 유전자 산점도
  ### ======================================================================================= ###
  
  message("--- 🎯 [Script 5.6] Starting Single-Gene Correlation GSEA (Guilt-by-Association) ---")
  
  # --- 0. 라이브러리 로드 ---
  suppressMessages({
    library(tidyverse); library(data.table); library(writexl); library(ggplot2)
    library(clusterProfiler); library(org.Hs.eg.db); library(ReactomePA); library(enrichplot)
  })
  
  # --- 1. 설정 및 경로 ---
  # [FIX-PATH] P-12 가 data_dir 에 암종 폴더를 추가했으므로 root_dir 도 맞춘다. #   Part 1 저장 경로: main_output_dir / COHORT_PLAN$cancer / 0_Base_Data root_dir <- "D:/Combined_Analysis_Results_v26_Normal-Recurrence DEG-ML(NR개량r)"
  data_dir <- file.path(root_dir, "0_Base_Data")
  
  current_path <- file.path(root_dir, paste0("Result_", track_name))
  data_dir <- file.path(root_dir, "0_Base_Data")
  
  sg_gsea_dir <- file.path(current_path, "13_Ultimate_Advanced_Analysis", "9_Single_Gene_GSEA")
  dir.create(sg_gsea_dir, recursive = TRUE, showWarnings = FALSE)
  
  # 데이터 로드
  message("-> Loading TRAINING Meta & Expression Data for GSEA...")
  meta <- if(exists("curr_set")) readRDS(file.path(data_dir, paste0("Combined_Meta_", curr_set, ".rds"))) else readRDS(file.path(data_dir, "Combined_Meta_TRAIN.rds"))
  expr <- if(exists("curr_set")) readRDS(file.path(data_dir, paste0("Combined_Expr_", curr_set, ".rds"))) else readRDS(file.path(data_dir, "Combined_Expr_TRAIN.rds"))
  
  # ID 보정
  if(!"Sample" %in% colnames(meta)) {
    if("Sample_ID" %in% colnames(meta)) meta <- meta %>% dplyr::rename(Sample = Sample_ID)
    else meta <- meta %>% rownames_to_column("Sample")
  }
  meta$Sample <- gsub("\\.", "-", meta$Sample)
  colnames(expr) <- gsub("\\.", "-", colnames(expr))
  
  # Primary 종양 샘플만 추출 (암세포 내에서의 네트워크를 보기 위함)
  pri_samples <- meta %>% filter(Group == "Recurrence") %>% pull(Sample)
  pri_samples <- intersect(pri_samples, colnames(expr))
  expr_pri <- as.matrix(expr[, pri_samples])
  
  # --- 2. 분석할 타겟 마커 선정 (Grand Master 최상위 + DEG 상/하위 5개씩 통합) ---
  message("-> Loading Targets for Single-Gene GSEA...")
  
  # (A)  [PATCH 3-3] Grand Master 최상위 3개 추출 (Meta-Voting 결과 연동)
  master_file <- file.path(root_dir, paste0("Result_", track_name), "13_Ultimate_Advanced_Analysis", "3_ML_Tournament", "00_FINAL_META_MASTER_RANKING.xlsx")
  
  target_ml <- c()
  if(file.exists(master_file)) {
    library(readxl)
    # Final_Master_Score(메타 AI가 채점한 최종 점수) 기준으로 내림차순 정렬
    ml_imp <- read_xlsx(master_file) %>% arrange(desc(Final_Master_Score))
    target_ml <- ml_imp %>% head(20) %>% pull(Gene) # 궁극의 1, 2, 3위 마커 추출
    message(sprintf("   -> ✅ Loaded %d Grand Master Markers: %s", length(target_ml), paste(target_ml, collapse=", ")))   # [FIX-C] 구: "Top 3" 고정 표기
  } else {
    message("   !! Warning: Master Ranking file not found. Using fallback genes.")
    target_ml <- c("SNORD109A", "BCYRN1", "RN7SK") # 기본값 폴백
  }
  
  # (B)  [NEW] DEG 상위/하위 5개 추출 (최적화 모드)
  target_deg_up <- c()
  target_deg_down <- c()
  deg_file <- file.path(current_path, "1_DEG_Volcano", "DEG_Results.tsv")
  
  if(file.exists(deg_file)) {
    deg_res <- data.table::fread(deg_file)
    
    # 연산 안정성을 위해 5개로 조정
    n_deg <- 5 
    
    target_deg_up <- deg_res %>% filter(Significance=="Upregulated") %>% arrange(adj.P.Val) %>% head(n_deg) %>% pull(Gene)
    target_deg_down <- deg_res %>% filter(Significance=="Downregulated") %>% arrange(adj.P.Val) %>% head(n_deg) %>% pull(Gene)
    message(paste("   -> Loaded Top", n_deg, "Up & Down DEGs."))
  } else {
    message("   !! DEG file not found. Skipping DEG targets.")
  }
  
  # (C) 최종 타겟 통합 및 유효성 검사 (expr_pri 매트릭스에 존재하는 유전자만 교집합)
  target_markers <- unique(c(target_ml, target_deg_up, target_deg_down))
  target_markers <- intersect(target_markers, rownames(expr_pri))
  
  message(paste("-> Total Target Markers for Single-Gene GSEA:", length(target_markers), "genes (Optimized for speed and stability)"))
  
  # --- 3. 단일 마커 GSEA 실행 루프 ---
  for(marker in target_markers) {
    message(paste0("\n>>> 🔍 Running Correlation-GSEA for: [ ", marker, " ] (", which(target_markers == marker), "/", length(target_markers), ")"))
    
    marker_dir <- file.path(sg_gsea_dir, marker)
    dir.create(marker_dir, showWarnings = FALSE)
    
    # (A) 상관계수(Pearson) 일괄 계산
    marker_expr <- expr_pri[marker, , drop=FALSE]
    cor_res <- cor(t(expr_pri), t(marker_expr), method="pearson", use="complete.obs")
    
    cor_df <- data.frame(Gene = rownames(cor_res), Correlation = as.numeric(cor_res)) %>%
      filter(!is.na(Correlation)) %>%
      arrange(desc(Correlation))
    
    write_xlsx(cor_df, file.path(marker_dir, paste0("1_All_Genes_Correlation_with_", marker, ".xlsx")))
    
    # (B) GSEA를 위한 Ranked List 준비
    cor_mapped <- cor_df %>%
      mutate(Entrez = mapIds(org.Hs.eg.db, keys=Gene, column="ENTREZID", keytype="SYMBOL", multiVals="first")) %>%
      filter(!is.na(Entrez))
    
    gene_list <- cor_mapped$Correlation
    names(gene_list) <- cor_mapped$Entrez
    gene_list <- sort(gene_list, decreasing = TRUE)
    
    # (C) GSEA 실행 (GO BP & Reactome)
    # 1. GO BP
    tryCatch({
      gse_go <- tryCatch(gseGO(geneList = gene_list, OrgDb = org.Hs.eg.db, ont = "BP", pvalueCutoff = 0.05, pAdjustMethod = "BH", minGSSize = 15, maxGSSize = 500, eps = 0, nPermSimple = 10000, verbose = FALSE),   # [FIX-GSEA-NPERM 261017g]
                         error = function(e) gseGO(geneList = gene_list, OrgDb = org.Hs.eg.db, ont = "BP", pvalueCutoff = 0.05, pAdjustMethod = "BH", minGSSize = 15, maxGSSize = 500, eps = 0, verbose = FALSE))   # nPermSimple 을 못 받는 판본이면 구 동작
      if(!is.null(gse_go) && nrow(gse_go) > 0) {
        gse_go <- setReadable(gse_go, OrgDb = org.Hs.eg.db, keyType = "ENTREZID")
        write_xlsx(as.data.frame(gse_go), file.path(marker_dir, paste0("2_GSEA_GO_BP_", marker, ".xlsx")))
        
        p_ridge <- ridgeplot(gse_go, showCategory=15) + ggtitle(paste(marker, "Associated GO Pathways"))
        ggsave(file.path(marker_dir, "Plot_GO_Ridgeplot.jpg"), p_ridge, width=10, height=8)
        
        p_gse <- gseaplot2(gse_go, geneSetID = 1:min(3, nrow(gse_go)), pvalue_table = TRUE, title = paste(marker, "Top GO"))
        ggsave(file.path(marker_dir, "Plot_GO_Running_Score.jpg"), p_gse, width=10, height=8)
      }
    }, error = function(e) message("   !! GO GSEA Error: ", e$message))
    
    # 2. Reactome
    tryCatch({
      gse_reac <- tryCatch(gsePathway(geneList = gene_list, organism = "human", pvalueCutoff = 0.05, pAdjustMethod = "BH", minGSSize = 15, maxGSSize = 500, nPermSimple = 10000, verbose = FALSE),   # [FIX-GSEA-NPERM 261017g]
                           error = function(e) gsePathway(geneList = gene_list, organism = "human", pvalueCutoff = 0.05, pAdjustMethod = "BH", minGSSize = 15, maxGSSize = 500, verbose = FALSE))   # [FIX-EPS] 판본이 eps · nPermSimple 을 못 받으면 구 동작
      if(!is.null(gse_reac) && nrow(gse_reac) > 0) {
        gse_reac <- setReadable(gse_reac, OrgDb = org.Hs.eg.db, keyType = "ENTREZID")
        write_xlsx(as.data.frame(gse_reac), file.path(marker_dir, paste0("3_GSEA_Reactome_", marker, ".xlsx")))
        
        p_ridge_reac <- ridgeplot(gse_reac, showCategory=15) + ggtitle(paste(marker, "Associated Reactome Pathways"))
        ggsave(file.path(marker_dir, "Plot_Reactome_Ridgeplot.jpg"), p_ridge_reac, width=10, height=8)
      }
    }, error = function(e) message("   !! Reactome GSEA Error: ", e$message))
    
    # (D) Top 상관관계 유전자 산점도 (가장 비슷하게 움직이는 유전자 Top 4 시각화)
    tryCatch({
      top_4_genes <- cor_df %>% filter(Gene != marker) %>% head(4) %>% pull(Gene)
      plot_list <- list()
      for(tg in top_4_genes) {
        tmp_df <- data.frame(Marker = as.numeric(expr_pri[marker, ]), Target = as.numeric(expr_pri[tg, ]))
        r_val <- round(cor(tmp_df$Marker, tmp_df$Target), 3)
        p <- ggplot(tmp_df, aes(x=Marker, y=Target)) +
          geom_point(alpha=0.6, color="#E41A1C") + geom_smooth(method="lm", color="blue") +
          theme_bw() + labs(title=paste(tg, "(r =", r_val, ")"), x=marker, y=tg)
        plot_list[[tg]] <- p
      }
      if(length(plot_list) > 0) {
        library(gridExtra)
        p_grid <- arrangeGrob(grobs = plot_list, ncol=2)
        ggsave(file.path(marker_dir, "Plot_Top_Correlated_Genes_Scatter.jpg"), p_grid, width=8, height=7)
      }
    }, error = function(e) message("   !! Scatter Error: ", e$message))
    
    message(paste("   ✅ [Complete]", marker))
    
    #  [에러 방지용] R 메모리 누수를 막기 위해 루프 한 바퀴마다 메모리 강제 정리
    gc() 
  }
  
  message("\n✅✅ [Script 5.6] Single-Gene Correlation GSEA Completed Successfully!")
  
  
  
  
  ### ======================================================================================= ###
  ### [MASTER v50.0] Script 8: The Missing Link - Logic & Multi-Omics Integration            ###
  ### [통합사항] 1. Paradox Filter (logFC vs HR) 엔진 탑재: PRODH 등 모순 마커 전수 제거     ###
  ###            2. v36.2의 모든 모듈 (Table 1, Lollipop, ssGSEA, MR, Bridge) 완전 복구       ###
  ###            3. 모든 시각화 및 Index 산출을 'Clean Biomarkers' 기준으로 자동 동기화      ###
  ### ======================================================================================= ###
  
  # --- 0. 라이브러리 로드 (v36.2 리스트 100% 유지) ---
  message("--- [Script 8 v50.0] Loading Full Advanced Modules ---")
  suppressMessages({
    pkgs <- c("tidyverse", "survival", "survminer", "caret", "randomForest", "xgboost", 
              "glmnet", "e1071", "pROC", "timeROC", "rms", "tableone", "writexl", 
              "corrplot", "ggpubr", "naivebayes", "viridis", "pheatmap", "RColorBrewer", 
              "readxl", "GSVA", "patchwork", "ggsci", "data.table", "gridExtra", "grid") 
    new_pkgs <- pkgs[!(pkgs %in% installed.packages()[,"Package"])]
    if(length(new_pkgs)) install.packages(new_pkgs)
    
    library(tidyverse); library(survival); library(survminer); library(caret)
    library(randomForest); library(pROC); library(timeROC); library(rms)
    library(tableone); library(writexl); library(corrplot); library(ggpubr)
    library(viridis); library(pheatmap); library(RColorBrewer); library(readxl)
    library(patchwork); library(ggsci); library(data.table); library(gridExtra); library(grid)
    
    if (!requireNamespace("immunedeconv", quietly = TRUE)) remotes::install_github("omnideconv/immunedeconv")
    library(immunedeconv)
    if (!requireNamespace("GSVA", quietly = TRUE)) BiocManager::install("GSVA")
    library(GSVA)
    library(TwoSampleMR); library(ieugwasr); library(AnnotationDbi); library(org.Hs.eg.db)
  })
  
  # --- 1. 설정 및 데이터 로드 ---
  # [FIX-PATH] P-12 가 data_dir 에 암종 폴더를 추가했으므로 root_dir 도 맞춘다. #   Part 1 저장 경로: main_output_dir / COHORT_PLAN$cancer / 0_Base_Data 
  root_dir <- "D:/Combined_Analysis_Results_v26_Normal-Recurrence DEG-ML(NR개량r)" 
  data_dir <- file.path(root_dir, "0_Base_Data")
  
  #  [Sync] Script 5 v10.0의 DEG 기반 단일 트랙으로 고정
  track_name <- if(exists("curr_set")) paste0("01_DEG_POOL_", curr_set) else "01_DEG_POOL"
  
  current_path <- file.path(root_dir, paste0("Result_", track_name))
  adv_dir <- file.path(current_path, "13_Ultimate_Advanced_Analysis")
  
  # 출력 폴더 생성 (v36.2 구조 유지)
  dir_tab1 <- file.path(adv_dir, "1_Clinical_Table1"); dir.create(dir_tab1, showWarnings = FALSE, recursive = TRUE)
  dir_surv <- file.path(adv_dir, "2_Survival_Analysis"); dir.create(dir_surv, showWarnings = FALSE, recursive = TRUE)
  dir_ml   <- file.path(adv_dir, "3_ML_Benchmarking"); dir.create(dir_ml, showWarnings = FALSE, recursive = TRUE)
  dir_imm  <- file.path(adv_dir, "4_Immune_Network"); dir.create(dir_imm, showWarnings = FALSE, recursive = TRUE)
  dir_nomo <- file.path(adv_dir, "5_Clinical_Nomogram"); dir.create(dir_nomo, showWarnings = FALSE, recursive = TRUE)
  dir_mr   <- file.path(adv_dir, "6_Mendelian_Randomization"); dir.create(dir_mr, showWarnings = FALSE, recursive = TRUE)
  bridge_dir <- file.path(adv_dir, "9_Advanced_Visuals", "Diagnostic_Transition_Bridge"); dir.create(bridge_dir, showWarnings = FALSE, recursive = TRUE)
  
  # --- [Helper] Dual Save Function (v36.2 유지) ---
  save_plot_combo <- function(plot_obj, path_without_ext, w=8, h=6) {
    try({ ggsave(paste0(path_without_ext, ".pdf"), plot_obj, width=w, height=h)
      ggsave(paste0(path_without_ext, ".jpg"), plot_obj, width=w, height=h, dpi=300) }, silent=TRUE) }
  save_base_plot <- function(plot_func, path_without_ext, w=8, h=8) {
    pdf(paste0(path_without_ext, ".pdf"), width=w, height=h); plot_func(); dev.off()
    jpeg(paste0(path_without_ext, ".jpg"), width=w*300, height=h*300, res=300); plot_func(); dev.off() }
  
  message("-> Loading Data & Script 5 Result...")
  expr <- if(exists("curr_set")) readRDS(file.path(data_dir, paste0("Combined_Expr_", curr_set, ".rds"))) else readRDS(file.path(data_dir, "Combined_Expr_TRAIN.rds"))
  meta <- if(exists("curr_set")) readRDS(file.path(data_dir, paste0("Combined_Meta_", curr_set, ".rds"))) else readRDS(file.path(data_dir, "Combined_Meta_TRAIN.rds"))
  deg_res <- fread(file.path(current_path, "1_DEG_Volcano", "DEG_Results.tsv")) %>% as.data.frame()
  
  meta$Sample <- gsub("\\.", "-", meta$Sample); colnames(expr) <- gsub("\\.", "-", colnames(expr))
  
  #  [NEW] Script 5 v10.0 ML Flagged 데이터 로드
  ml_flagged_file <- file.path(adv_dir, "3_ML_Tournament", "Final_Consensus_Biomarkers_Flagged.xlsx")
  if(!file.exists(ml_flagged_file)) stop("!! Script 5 v10.0 ML 결과를 먼저 생성해야 합니다.")
  ml_targets_raw <- read_excel(ml_flagged_file)
  
  
  
  ### [Gatekeeper] Script 5 Gatekeeper 결과 채택 (재판정 없음) ###
  # ══════════════════════════════════════════════════════════════════════
  # [SCRIPT8-GATE-SYNC 261017f · 11-개량6e 와 같은 수정] Script 8 은 Gatekeeper 를 다시 돌리지 않고 Script 5 결과를 그대로 쓴다
  #   개량6d 까지: Script 5 통과 유전자만 다시 Cox → BH(m = 통과 수) → Paradox 로 재판정 → Script 5 가 RELAXED 일 때
  #                m 이 줄어 목록이 달라질 수 있었다 (개량6d N-P: Script 5 RELAXED 68개 ↔ Script 8 STRICT 3개).
  #                Paradox 로 거른 뒤에 BH 를 다시 거는 것이라 FDR 해석도 성립하지 않는다.
  #   수정      : target_genes = Script 5 Clean_Biomarkers (RF 순위 그대로) · 모드 = Script 5 Gate_Meta ·
  #                Raw_Survival_Check 도 Script 5 표를 옮김 → 보고서 08 시트 · Script 10 · Script 8/9 가 같은 목록을 본다.
  # ══════════════════════════════════════════════════════════════════════
  message("\n### [Gatekeeper] Script 5 Gatekeeper 결과 채택 (재판정 없음 · SCRIPT8-GATE-SYNC) ###")
  
  # [FIX-COXGRP] 이 트랙의 Cox 대상 그룹 단일 선언 (Script 8 Module 2 · Script 9 가 씀)
  COX_GROUP <- "Recurrence"
  
  .s5_meta <- tryCatch(as.data.frame(read_excel(ml_flagged_file, sheet = "Gate_Meta")), error = function(e) NULL)
  .s5_raw  <- tryCatch(as.data.frame(read_excel(ml_flagged_file, sheet = "Raw_Survival_Check")), error = function(e) NULL)
  gatekeeper_mode <- if (!is.null(.s5_meta) && "Gatekeeper_Mode" %in% colnames(.s5_meta)) as.character(.s5_meta$Gatekeeper_Mode[1]) else NA_character_
  if (is.na(gatekeeper_mode)) stop("[SCRIPT8-GATE-SYNC] Script 5 의 Gate_Meta 시트를 읽지 못함: ", ml_flagged_file)
  
  target_genes <- unique(as.character(ml_targets_raw$Gene))
  target_genes <- target_genes[!is.na(target_genes) & nzchar(target_genes)]
  .t8_off <- setdiff(target_genes, rownames(expr))
  if (length(.t8_off)) {
    message(sprintf("   ⚠️ [SCRIPT8-GATE-SYNC] 발현 행렬에 없는 %d개 제외: %s", length(.t8_off), paste(head(.t8_off, 10), collapse = ", ")))
    target_genes <- setdiff(target_genes, .t8_off)
  }
  if (length(target_genes) < 2) stop("[SCRIPT8-GATE-SYNC] Script 5 통과 유전자가 2개 미만 — Script 5 결과를 확인하십시오")
  
  surv_check_df <- if (!is.null(.s5_raw) && "Gene" %in% colnames(.s5_raw)) .s5_raw else data.frame(Gene = target_genes)
  clean_genes_df <- surv_check_df[match(target_genes, surv_check_df$Gene), , drop = FALSE]
  clean_genes_df$Gene <- target_genes
  
  # 메타 기록 저장 (Gate_Meta 시트 유지 · 출처 명시)
  write_xlsx(list(
    "Clean_Biomarkers"   = clean_genes_df,
    "Raw_Survival_Check" = surv_check_df,
    "Gate_Meta"          = data.frame(
      Track = "N-R", Cox_Group = paste(COX_GROUP, collapse = "+"),
      Gatekeeper_Mode = gatekeeper_mode, N_Input = nrow(ml_targets_raw),
      N_Passed = length(target_genes),
      Source = "Script 5 Final_Consensus_Biomarkers_Flagged.xlsx 그대로 (SCRIPT8-GATE-SYNC · 재판정 없음)",
      stringsAsFactors = FALSE)
  ), file.path(dir_surv, "00_Paradox_Filter_Report.xlsx"))
  
  message(sprintf("   -> Clean Biomarkers Confirmed: %d (Mode: %s · Script 5 결과 그대로)", length(target_genes), gatekeeper_mode))
  
  
  ### ======================================================================================= ###
  ### [Module 1] Clinical Baseline Table (v36.2 복구)                                       ###
  ### ======================================================================================= ###
  message("\n### [Module 1] Generating Table 1 ###")
  try({
    vars_exist <- intersect(c("Age", "Gender", "Grade", "IDH_status", "MGMT_status", "OS_Status"), colnames(meta))
    table1 <- CreateTableOne(vars = vars_exist, strata = "Group", data = meta, test = TRUE)
    write.csv(print(table1, quote=FALSE, noSpaces=TRUE, printToggle=FALSE), file.path(dir_tab1, "Table1_Baseline.csv"))
  })
  
  
  # =======================================================================================
  # [Module 2] Stratified Multi-Survival Analysis (OS, RFS, DES) - Grand Unified
  # =======================================================================================
  message("\n### [Module 2] Stratified Risk Stratification & Multi-Survival Analysis ###")
  
  # 1. 학습/검증셋 데이터 로드 (INTERNAL 로드 제거)
  train_expr <- readRDS(file.path(data_dir, "Combined_Expr_TRAIN.rds"))
  train_meta <- readRDS(file.path(data_dir, "Combined_Meta_TRAIN.rds"))
  ext_expr   <- readRDS(file.path(data_dir, "Combined_Expr_EXTERNAL.rds"))
  ext_meta   <- readRDS(file.path(data_dir, "Combined_Meta_EXTERNAL.rds"))
  
  # 2. 훈련셋(TRAIN) 기반 Cox 모델 학습
  # target_genes는 이전 단계(Paradox Filter 등)에서 확정된 마커 리스트
  sig_genes_for_cox <- target_genes[1:min(10, length(target_genes))] 
  f_multi <- as.formula(paste("Surv(OS_Time, OS_Status) ~", paste(paste0("`", sig_genes_for_cox, "`"), collapse="+")))
  
  train_data_full <- cbind(train_meta, as.data.frame(t(train_expr[sig_genes_for_cox, ])))
  # [FIX-B4] 적합 집합: 생존 대상군 · 환자당 1샘플 · 유효 생존 (구: TRAIN 전 샘플 — 정상·다른 군·반복 채취 포함)
  .cox_grp <- if (exists("COX_GROUP")) COX_GROUP else "Recurrence"
  .pid_col <- intersect(c("PatientID", "Patient_ID_short", "Patient_ID"), colnames(train_data_full))[1]
  .fit_set <- train_data_full[train_data_full$Group %in% .cox_grp & !is.na(train_data_full$OS_Status) &
                              suppressWarnings(as.numeric(train_data_full$OS_Time)) > 0 &
                              !is.na(train_data_full$OS_Time), , drop = FALSE]
  if (!is.na(.pid_col)) .fit_set <- .fit_set[!duplicated(.fit_set[[.pid_col]]), , drop = FALSE]
  message(sprintf("   [FIX-B4] Cox 적합 집합: %s · %d 환자 (TRAIN %d 샘플 중)", paste(.cox_grp, collapse = "+"),
                  nrow(.fit_set), nrow(train_data_full)))
  fit_multi <- coxph(f_multi, data = .fit_set)
  train_data_full <- .fit_set   # 위험군 기준(중앙값)도 같은 적합 집합에서
  
  # 3. 모델 적용 함수
  apply_risk_strat <- function(expr_mat, meta_df, fit_obj, train_ref) {
    # [FIX-BT 261019o] coxph 계수 이름은 하이픈 등 R 문법에 안 맞는 유전자 이름에 백틱이 붙는다 (`STXBP5-AS1`) — 떼고 발현 행 이름과 맞춘다
    #   구: 백틱 붙은 이름이 행 이름과 안 맞아 그 유전자가 test_data 에서 빠짐 → predict() 가 "객체 'STXBP5-AS1'를 찾을 수 없습니다" 로 중단 (GBM 12 N-R · 261018n)
    .coef_genes <- gsub("^`|`$", "", names(fit_obj$coefficients))
    .miss_genes <- setdiff(.coef_genes, rownames(expr_mat))
    if (length(.miss_genes)) stop(sprintf("[FIX-BT] 위험 모형 유전자 %d개가 발현 행렬에 없음: %s", length(.miss_genes), paste(.miss_genes, collapse = ", ")))
    valid_genes <- intersect(.coef_genes, rownames(expr_mat))
    test_data <- cbind(meta_df, as.data.frame(t(expr_mat[valid_genes, , drop=FALSE])))
    
    test_data$Risk_Score <- predict(fit_obj, newdata = test_data, type="risk")
    
    # 훈련셋의 중앙값을 기준으로 High/Low 분류 적용 (가장 중요: 기준의 고정)
    median_train <- median(predict(fit_obj, newdata = train_ref, type="risk"))
    test_data$Risk_Group <- factor(ifelse(test_data$Risk_Score > median_train, "High-Risk", "Low-Risk"),
                                   levels = c("Low-Risk", "High-Risk"))
    return(test_data)
  }
  
  # 4. 검증 리스트에서 INTERNAL 제외
  risk_list <- list(
    TRAIN    = apply_risk_strat(train_expr, train_meta, fit_multi, train_data_full),
    EXTERNAL = apply_risk_strat(ext_expr, ext_meta, fit_multi, train_data_full)
  )
  
  # -----------------------------------------------------------------------
  # 4. [NEW] 다중 생존 지표 (OS, RFS, DES) 통합 시각화 루프
  # -----------------------------------------------------------------------
  surv_targets <- list(
    Overall_Survival = c("OS_Time", "OS_Status"),
    Recurrence_Free_Survival = c("RFS_Time", "RFS_Status"),
    Disease_Specific_Survival = c("DES_Time", "DES_Status")
  )
  
  for(st_name in names(surv_targets)) {
    time_col <- surv_targets[[st_name]][1]
    stat_col <- surv_targets[[st_name]][2]
    
    message(paste("   -> Processing Metric:", st_name))
    
    for(set_name in names(risk_list)) {
      # 해당 지표 데이터가 있는 샘플만 필터링
      dat_sub <- risk_list[[set_name]] %>%
        filter(!is.na(.[[time_col]]) & .[[time_col]] > 0 & !is.na(.[[stat_col]]))
      # [FIX-M2-GROUP 261017h] Cox 를 적합한 군만 · 환자당 1샘플로 그린다
      #   구: 생존 정보가 있는 모든 표본 — N-P 는 재발 표본까지, N-R · P-R 은 원발 표본과 GSE121720 원발까지 섞였다
      dat_sub <- dat_sub %>% filter(Group %in% .cox_grp)
      .pc_m2 <- intersect(c("PatientID", "Patient_ID_short", "Patient_ID"), colnames(dat_sub))[1]
      if (!is.na(.pc_m2)) dat_sub <- dat_sub[!(duplicated(dat_sub[[.pc_m2]]) & !is.na(dat_sub[[.pc_m2]])), , drop = FALSE]
      message(sprintf("      [FIX-M2-GROUP] %s · %s: %s 군 %d 샘플", set_name, st_name, paste(.cox_grp, collapse = "+"), nrow(dat_sub)))
      
      if(nrow(dat_sub) < 15) {
        message(paste("      ! Skipping", set_name, ": Insufficient data for", st_name))
        next
      }
      
      # 저장 폴더 생성 (예: .../2_Survival_Analysis/Recurrence_Free_Survival)
      sub_dir <- file.path(dir_surv, st_name)
      dir.create(sub_dir, showWarnings = FALSE, recursive = TRUE)
      
      # (A) KM Plot
      formula_km <- as.formula(paste0("Surv(", time_col, ", ", stat_col, ") ~ Risk_Group"))
      fit_km <- survfit(formula_km, data = dat_sub)
      # 🚨 [핵심 패치] ggsurvplot의 동적 포뮬러 파싱 에러(symbol subset) 방어
      fit_km$call$formula <- formula_km
      p_km <- ggsurvplot(fit_km, data = dat_sub, pval=TRUE, 
                         palette=c("#377EB8", "#E41A1C"), # Low: Blue, High: Red
                         title=paste0(st_name, " (", set_name, ")"),
                         subtitle=paste("Model trained on TRAIN-OS data"),
                         ggtheme = theme_bw(), risk.table = TRUE)
      
      save_base_plot(function() print(p_km), file.path(sub_dir, paste0("KM_", set_name)))
      
      # (B) Time-dependent ROC (1년, 2년)
      try({
        save_base_plot(function() {
          roc_res <- timeROC(T = dat_sub[[time_col]], delta = dat_sub[[stat_col]], 
                             marker = dat_sub$Risk_Score, cause = 1, 
                             times = c(365, 730), iid = TRUE)
          plot(roc_res, time = 365, col = "red", title = paste("ROC:", st_name, "-", set_name))
          plot(roc_res, time = 730, add = TRUE, col = "blue")
          legend("bottomright", legend = c("1-Year", "2-Year"), col = c("red", "blue"), lty = 1)
        }, file.path(sub_dir, paste0("ROC_", set_name)))
      }, silent = TRUE)
    }
  }
  
  # 이후 모듈(면역 등)을 위해 메인 변수 업데이트 (기본값은 TRAIN 설정)
  pri_meta_risk <- risk_list$TRAIN
  
  ### ======================================================================================= ###
  ### [Module 4.A] Immune Deconvolution (Lollipop & Stacked Bar - v36.2 복구)                ###
  ### ======================================================================================= ###
  message("\n### [Module 4.A] Immune Deconvolution ###")
  try({
    imm_res <- deconvolute(pmax(as.matrix(2^expr - 1), 0), method = "quantiseq") %>% as.data.frame()
    df_imm_plot <- imm_res %>% pivot_longer(cols = -cell_type, names_to="Sample", values_to="Score") %>%
      left_join(meta %>% dplyr::select(Sample, Group), by="Sample") %>% filter(!is.na(Group))
    
    p_bar <- ggplot(df_imm_plot, aes(x=Group, y=Score, fill=cell_type)) + geom_bar(stat="identity", position="fill") + scale_fill_viridis_d(option="turbo") + theme_bw()
    save_plot_combo(p_bar, file.path(dir_imm, "1_Immune_Composition_Barplot"))
    
    df_diff <- df_imm_plot %>% group_by(cell_type, Group) %>% summarise(Mean=mean(Score, na.rm=T)) %>% pivot_wider(names_from=Group, values_from=Mean) %>% mutate(Diff = Recurrence - Normal)
    
    p_lolli <- ggplot(df_diff, aes(x=reorder(cell_type, Diff), y=Diff, color=Diff>0)) + 
      geom_segment(aes(xend=reorder(cell_type, Diff), y=0, yend=Diff), linewidth=1.2) + 
      geom_point(size=4) + 
      coord_flip() + 
      theme_bw()
    
    save_plot_combo(p_lolli, file.path(dir_imm, "2_Immune_Change_Lollipop"))
  })
  
  ### ======================================================================================= ###
  ### [Module 4.A] Universal Multi-Engine Immune Deconvolution (2-Way & 3-Way Auto-Sync)      ###
  ### ======================================================================================= ###
  message("\n### [Module 4.A] Universal Multi-Engine Immune Deconvolution ###")
  
  # --- 디콘볼루션 구동 및 시각화 자동화 함수 (투웨이/쓰리웨이 완벽 호환) ---
  run_and_plot_deconv_universal <- function(method_name, expr_mat, meta_df, out_dir) {
    tryCatch({
      message(paste(" -> Running", toupper(method_name), "Engine..."))
      
      # 1. 디콘볼루션 실행
      imm_res <- deconvolute(pmax(as.matrix(2^expr_mat - 1), 0), method = method_name) %>% as.data.frame()
      
      # 2. 메타데이터 병합
      df_long <- imm_res %>% 
        pivot_longer(cols = -cell_type, names_to="Sample", values_to="Score") %>%
        left_join(meta_df %>% dplyr::select(Sample, Group), by="Sample") %>% 
        filter(!is.na(Group))
      
      # [핵심 로직] 순수 면역 지형 마스킹 (암세포/기질세포 등 비면역 스코어 제거)
      df_long_pure <- df_long %>% 
        filter(!cell_type %in% c("uncharacterized cell", "otherCells", "Cancer_cells", "Stroma_cells", "MicroenvironmentScore", "StromaScore", "ImmuneScore"))
      
      # 3. 100% 누적 막대 그래프 (2-Way, 3-Way 모두 x축에 자동 할당)
      p_bar <- ggplot(df_long_pure, aes(x=Group, y=Score, fill=cell_type)) + 
        geom_bar(stat="identity", position="fill") + 
        scale_fill_viridis_d(option="turbo") + 
        theme_bw() + 
        labs(title=paste("Pure Immune Landscape (", toupper(method_name), ")", sep=""), y="Relative Fraction")
      
      save_plot_combo(p_bar, file.path(out_dir, paste0("1_Immune_Barplot_", toupper(method_name))), w=8, h=6)
      
      # 4. Lollipop 변화량 차트 (동적 그룹 계산 로직)
      df_diff <- df_long_pure %>% 
        group_by(cell_type, Group) %>% 
        summarise(Mean=mean(Score, na.rm=T), .groups="drop") %>% 
        pivot_wider(names_from=Group, values_from=Mean)
      
      # 현재 메타데이터에 존재하는 그룹 레벨 파악 (예: Normal, Primary, Recurrence)
      grp_levels <- if(is.factor(meta_df$Group)) levels(meta_df$Group) else unique(as.character(meta_df$Group))
      grp_levels <- intersect(grp_levels, colnames(df_diff))
      
      # 비교할 2개 이상의 그룹이 존재할 때만 Lollipop 차트 생성
      if(length(grp_levels) >= 2) {
        g_base <- grp_levels[1] # 기준점 (보통 Normal 또는 Primary)
        g_target <- grp_levels[length(grp_levels)] # 타겟점 (보통 Primary 또는 Recurrence)
        
        # 동적 Column 차이 계산 (Target - Base)
        df_diff <- df_diff %>% 
          mutate(Diff = .data[[g_target]] - .data[[g_base]]) %>% 
          filter(Diff != 0 & !is.na(Diff))
        
        # 세포 종류가 너무 많을 경우 시각적 충돌 방지를 위해 Top 20만 추출
        top_diff <- df_diff %>% arrange(desc(abs(Diff))) %>% head(20)
        
        p_lolli <- ggplot(top_diff, aes(x=reorder(cell_type, Diff), y=Diff, color=Diff>0)) + 
          geom_segment(aes(xend=reorder(cell_type, Diff), y=0, yend=Diff), linewidth=1.2) + 
          geom_point(size=4) + coord_flip() + theme_bw() +
          scale_color_manual(values=c("TRUE"="#E41A1C", "FALSE"="#377EB8"), name=paste("Increased in", g_target)) +
          labs(title=paste("Top Immune Cell Dynamics (", toupper(method_name), ")", sep=""), 
               subtitle=paste("Comparison:", g_target, "vs", g_base),
               x="Cell Type", y=paste("Mean Score Difference (", g_target, " - ", g_base, ")", sep=""))
        
        save_plot_combo(p_lolli, file.path(out_dir, paste0("2_Immune_Lollipop_", toupper(method_name))), w=9, h=7)
      }
      
      message("   ✅ ", toupper(method_name), " Engine Completed.")
      
    }, error = function(e) {
      message("   ⚠️ ", toupper(method_name), " Skipped/Error: ", e$message)
    })
  }
  
  # --- 엔진 순차 구동 실행 ---
  # 현재 환경의 매트릭스 변수명 자동 매핑 (3-way는 expr_u/meta_u, 2-way는 expr/meta를 주로 사용함)
  curr_expr <- if(exists("expr_u")) expr_u else expr
  curr_meta <- if(exists("meta_u")) meta_u else meta
  curr_dir_imm <- if(exists("dir_imm")) dir_imm else {
    temp_path <- file.path(getwd(), "Immune_Network")
    dir.create(temp_path, showWarnings=F)
    temp_path
  }
  
  # 1. EPIC (종양 특화 고해상도 T cell / Macrophage)
  run_and_plot_deconv_universal("epic", curr_expr, curr_meta, curr_dir_imm)
  
  # 2. xCell (64개 미세환경 세포 서브타입)
  run_and_plot_deconv_universal("xcell", curr_expr, curr_meta, curr_dir_imm)
  
  # 3. CIBERSORT (상대 비율 기반 22종 시그니처)
  #   [FIX-CB] immunedeconv 의 "cibersort" 는 원본 CIBERSORT.R 과 LM22 를 등록해야 돈다
  #   (set_cibersort_binary / set_cibersort_mat) — 구 코드는 등록이 없어 매번 "CIBERSORT.R is provided" 로 실패.
  #   설치된 Moonerss CIBERSORT 패키지의 cibersort() 를 immunedeconv 가 부르는 CIBERSORT() 이름으로 감싼
  #   어댑터를 만들어 등록한다. 4.A.1 과 같은 구현 · 같은 LM22. immunedeconv 규약상 perm = 0 (P-value 없음).
  tryCatch({
    if (!requireNamespace("CIBERSORT", quietly = TRUE))
      stop("CIBERSORT(Moonerss) 패키지 미설치 — devtools::install_github('Moonerss/CIBERSORT')")
    .cb_lm22 <- system.file("extdata", "LM22.txt", package = "CIBERSORT")
    if (!nzchar(.cb_lm22)) stop("CIBERSORT 패키지에 LM22.txt 없음")
    .cb_adapter <- file.path(tempdir(), "CIBERSORT_immunedeconv_adapter.R")
    writeLines(c(
      "CIBERSORT <- function(sig_matrix, mixture_file, perm = 0, QN = TRUE, absolute = FALSE, abs_method = 'sig.score', ...) {",
      "  if (isTRUE(absolute)) stop('Moonerss CIBERSORT does not support absolute mode')",
      "  CIBERSORT::cibersort(sig_matrix = sig_matrix, mixture_file = mixture_file, perm = perm, QN = QN)",
      "}"), .cb_adapter)
    immunedeconv::set_cibersort_binary(.cb_adapter)
    immunedeconv::set_cibersort_mat(.cb_lm22)
    message("   [FIX-CB] immunedeconv 에 CIBERSORT 등록 (Moonerss 어댑터 · LM22)")
  }, error = function(e) message("   ⚠️ [FIX-CB] CIBERSORT 등록 실패: ", e$message))
  message("\n -> Attempting CIBERSORT Engine...")
  run_and_plot_deconv_universal("cibersort", curr_expr, curr_meta, curr_dir_imm)
  
  ### ======================================================================================= ###
  ### [Module 4.B] Key Immune Markers (Violin & Corr Heatmap - v36.2 복구)                   ###
  ### ======================================================================================= ###
  message("\n### [Module 4.B] Key Immune Markers Analysis ###")
  valid_markers <- intersect(c(target_genes[1:10], "CD274", "CD68", "CD8A", "CTLA4", "PDCD1"), rownames(expr))
  df_markers <- t(expr[valid_markers, ]) %>% as.data.frame() %>% rownames_to_column("Sample") %>%
    left_join(meta %>% dplyr::select(Sample, Group), by="Sample") %>% filter(Group %in% c("Normal", "Recurrence")) %>%
    pivot_longer(cols = all_of(valid_markers), names_to = "Gene", values_to = "Expression")
  
  p_vio <- ggplot(df_markers, aes(x=Gene, y=Expression, fill=Group)) + geom_violin(alpha=0.6) + geom_boxplot(width=0.15, position=position_dodge(0.9)) + theme_bw() + coord_flip()
  save_plot_combo(p_vio, file.path(dir_imm, "3_Key_Immune_Markers_Violin"), w=11, h=8)
  
  
  ### ======================================================================================= ###
  ### [FIXED] Module 4.C: ssGSEA Analysis (GSVA 1.50+ Compatibility)                          ###
  ### ======================================================================================= ###
  message("\n### [Module 4.C] ssGSEA Analysis (Fixed) ###")
  
  tryCatch({
    expr_mat <- as.matrix(expr)
    immune_gs <- list(
      B_cells = c("CD19", "MS4A1"), 
      CD8_T_cells = c("CD8A", "CD8B", "GZMB"), 
      Macrophages = c("CD68", "CD163")
    )
    
    if (packageVersion("GSVA") >= "1.50.0") {
      # ssgseaParam에는 kcdf 인자가 필요 없습니다.
      param <- ssgseaParam(expr_mat, immune_gs)
      ssgsea_res <- gsva(param)
    } else {
      ssgsea_res <- gsva(expr_mat, immune_gs, method = "ssgsea", kcdf = "Gaussian")
    }
    
    df_ssgsea_long <- t(ssgsea_res) %>% 
      as.data.frame() %>% 
      rownames_to_column("Sample") %>% 
      left_join(meta %>% dplyr::select(Sample, Group), by="Sample") %>% 
      filter(Group %in% c("Normal", "Recurrence")) %>% 
      pivot_longer(cols = names(immune_gs), names_to = "CellType", values_to = "Score")
    
    p_dot <- ggplot(df_ssgsea_long, aes(x=CellType, y=Score, color=Group)) + 
      geom_jitter(position=position_jitterdodge(0.2), size=1.5, alpha=0.4) + 
      geom_boxplot(fill=NA, outlier.shape=NA) + 
      theme_bw() +
      labs(title="Immune Infiltration via ssGSEA", y="ssGSEA Score") +
      scale_color_manual(values=c("Normal"="#4DAF4A", "Recurrence"="#377EB8"))
    
    save_plot_combo(p_dot, file.path(dir_imm, "5_Immune_ssGSEA_Dotplot"), w=10, h=6)
    message(" ✅ Module 4.C 완료.")
  }, error = function(e) message(" !! ssGSEA Error: ", e$message))
  
  ### ======================================================================================= ###
  ### [Module 4.D] Comprehensive TME ssGSEA (TAMs, Exhaustion, Hypoxia, ESTIMATE proxy)       ###
  ### ======================================================================================= ###
  message("\n### [Module 4.D] Comprehensive TME & Functional ssGSEA ###")
  
  tryCatch({
    expr_mat <- as.matrix(expr)
    
    # GBM TME 핵심 시그니처 (결측치 에러 방지를 위해 매트릭스에 존재하는 유전자만 필터링)
    advanced_tme_gs_raw <- list(
      TAM_M1_AntiTumor = c("NOS2", "IRF5", "PTGS2", "IL1B", "IL12A", "IL12B", "STAT1"),
      TAM_M2_ProTumor  = c("CD163", "VSIG4", "MS4A4A", "MRC1", "ARG1", "IL10", "TGFB1"),
      T_Cell_Exhaustion = c("HAVCR2", "PDCD1", "LAG3", "CTLA4", "TIGIT", "CXCL13", "LAYN"),
      Hypoxia_Stress   = c("HIF1A", "VEGFA", "SLC2A1", "CA9", "PGK1", "ENO1", "LDHA"),
      Angiogenesis     = c("VEGFA", "VEGFB", "VEGFC", "FLT1", "KDR", "PECAM1", "CD34")
    )
    
    # 존재하는 유전자만 남기기 (에러 완벽 차단)
    advanced_tme_gs <- lapply(advanced_tme_gs_raw, function(genes) intersect(genes, rownames(expr_mat)))
    advanced_tme_gs <- advanced_tme_gs[lengths(advanced_tme_gs) >= 2] # 2개 미만인 세트 제외
    
    if(length(advanced_tme_gs) > 0) {
      if (packageVersion("GSVA") >= "1.50.0") {
        param_tme <- ssgseaParam(expr_mat, advanced_tme_gs)
        tme_ssgsea_res <- gsva(param_tme)
      } else {
        tme_ssgsea_res <- gsva(expr_mat, advanced_tme_gs, method = "ssgsea", kcdf = "Gaussian")
      }
      
      df_tme_long <- t(tme_ssgsea_res) %>% 
        as.data.frame() %>% 
        rownames_to_column("Sample") %>% 
        left_join(meta %>% dplyr::select(Sample, Group), by="Sample") %>% 
        filter(Group %in% c("Normal", "Recurrence")) %>% 
        pivot_longer(cols = names(advanced_tme_gs), names_to = "TME_Feature", values_to = "Score")
      
      # 1. TME Feature Boxplot (Normal vs Recurrence)
      p_tme_box <- ggplot(df_tme_long, aes(x=TME_Feature, y=Score, fill=Group)) + 
        geom_boxplot(alpha=0.8, outlier.shape=NA) + 
        scale_fill_manual(values=c("Normal"="#4DAF4A", "Recurrence"="#E41A1C")) +
        stat_compare_means(aes(group=Group), method="t.test", label="p.signif") +
        theme_bw() + 
        labs(title="Advanced TME Signatures (Normal vs Recurrence)", x="", y="ssGSEA Score") +
        theme(axis.text.x = element_text(angle=45, hjust=1, face="bold"))
      
      save_plot_combo(p_tme_box, file.path(dir_imm, "6_Advanced_TME_Signatures_Boxplot"), w=10, h=7)
      
      # 2. M1 vs M2 Ratio 계산 및 생존 분석 연계
      tme_wide <- t(tme_ssgsea_res) %>% as.data.frame() %>% rownames_to_column("Sample")
      if(all(c("TAM_M1_AntiTumor", "TAM_M2_ProTumor") %in% colnames(tme_wide))) {
        tme_wide$M2_M1_Ratio <- tme_wide$TAM_M2_ProTumor / (tme_wide$TAM_M1_AntiTumor + 0.001)
        
        df_ratio_surv <- tme_wide %>% 
          left_join(meta %>% dplyr::select(Sample, Group, OS_Time, OS_Status), by="Sample") %>%
          filter(Group == "Recurrence", !is.na(OS_Time), OS_Time > 0, !is.na(OS_Status)) %>%
          mutate(OS_Time = as.numeric(as.character(OS_Time)), OS_Status = as.numeric(as.character(OS_Status)))
        
        if(nrow(df_ratio_surv) > 10) {
          cut_ratio <- median(df_ratio_surv$M2_M1_Ratio, na.rm=TRUE)
          df_ratio_surv$Strata <- factor(ifelse(df_ratio_surv$M2_M1_Ratio > cut_ratio, "High M2/M1 Ratio", "Low M2/M1 Ratio"), 
                                         levels=c("Low M2/M1 Ratio", "High M2/M1 Ratio"))
          
          fit_ratio <- survfit(Surv(OS_Time, OS_Status) ~ Strata, data=df_ratio_surv)
          p_ratio_km <- ggsurvplot(fit_ratio, data=df_ratio_surv, pval=TRUE, 
                                   palette=c("#377EB8", "#E41A1C"), 
                                   title="Survival by TAM M2/M1 Ratio", ggtheme=theme_bw())
          save_base_plot(function() print(p_ratio_km), file.path(dir_imm, "7_TAM_Polarization_Ratio_KM_Plot"), w=6, h=7)
        }
      }
    }
  }, error = function(e) message(" !! Advanced TME Error: ", e$message))
  
  
  ### ======================================================================================= ###
  ### [Module 4.E] Comprehensive Immune Checkpoint (ICP) Profiling                            ###
  ### ======================================================================================= ###
  message("\n### [Module 4.E] Expanded Immune Checkpoint Profiling ###")
  
  tryCatch({
    # 확장된 면역관문 억제/자극 유전자 패널
    icp_genes <- c("CD274", "PDCD1", "CTLA4", "LAG3", "HAVCR2", "TIGIT", "IDO1", "CD276", "VTCN1", "SIGLEC15")
    valid_icp <- intersect(icp_genes, rownames(expr))
    
    if(length(valid_icp) > 2) {
      icp_expr <- t(expr[valid_icp, ]) %>% as.data.frame() %>% rownames_to_column("Sample") %>%
        left_join(meta %>% dplyr::select(Sample, Group), by="Sample") %>%
        filter(Group %in% c("Normal", "Recurrence"))
      
      # Heatmap을 위한 스케일링
      icp_mat <- scale(icp_expr[, valid_icp])
      rownames(icp_mat) <- icp_expr$Sample
      
      anno_row <- data.frame(Group = icp_expr$Group)
      rownames(anno_row) <- icp_expr$Sample
      
      pdf(file.path(dir_imm, "8_Expanded_ICP_Heatmap.pdf"), width=8, height=10)
      pheatmap(t(icp_mat), scale="none", cluster_cols=TRUE, cluster_rows=TRUE, 
               show_colnames=FALSE, annotation_col=anno_row, 
               annotation_colors=list(Group=c("Normal"="#4DAF4A", "Recurrence"="#E41A1C")),
               color=colorRampPalette(c("navy", "white", "firebrick3"))(100),
               main="Expanded Immune Checkpoint Landscape")
      dev.off()
    }
  }, error = function(e) message(" !! ICP Profiling Error: ", e$message))
  
  
  ### ======================================================================================= ###
  ### [Module 4.F] ML Winners vs TME Correlation Landscape                                    ###
  ### ======================================================================================= ###
  message("\n### [Module 4.F] Linking ML Biomarkers to TME Landscape ###")
  
  tryCatch({
    if(exists("tme_wide") && length(target_genes) > 0) {
      # 대상 마커 (최상위 10개)와 TME 스코어 병합
      top_ml_genes <- intersect(target_genes[1:min(10, length(target_genes))], rownames(expr))
      
      ml_expr_mat <- t(expr[top_ml_genes, ]) %>% as.data.frame() %>% rownames_to_column("Sample")
      cor_dat <- ml_expr_mat %>% inner_join(tme_wide, by="Sample")
      
      # 피어슨 상관계수 행렬 계산
      valid_tme_cols <- intersect(names(advanced_tme_gs), colnames(cor_dat))
      # [FIX-CORRPLOT] 행=ML 마커(7), 열=TME gene set(5) 이라 정사각이 아니다.
      #   order="hclust" 는 내부에서 dist()/hclust() 를 호출하며 정사각 상관행렬만 허용
      #   → "dissimilarities of improper length". 비정사각이면 정렬 고정 + is.corr=FALSE.
      if (length(top_ml_genes) < 2 || length(valid_tme_cols) < 2)
        stop(sprintf("상관 대상 부족 (marker=%d, TME=%d)",
                     length(top_ml_genes), length(valid_tme_cols)))
      
      cor_matrix <- cor(cor_dat[, top_ml_genes,   drop = FALSE],
                        cor_dat[, valid_tme_cols, drop = FALSE],
                        use = "pairwise.complete.obs")
      
      .is_sq <- (nrow(cor_matrix) == ncol(cor_matrix)) &&
        identical(rownames(cor_matrix), colnames(cor_matrix))
      
      pdf(file.path(dir_imm, "9_ML_Markers_vs_TME_Correlation.pdf"), width=10, height=8)
      corrplot(cor_matrix, method="color", type="full",
               order   = if (.is_sq) "hclust" else "original",
               is.corr = .is_sq,
               addCoef.col = "black", tl.col="black", tl.srt=45, number.cex = 0.7,
               col=colorRampPalette(c("#377EB8", "white", "#E41A1C"))(200),
               title="Correlation: Clean Biomarkers vs TME Features", mar=c(0,0,2,0))
      dev.off()
      
      # 엑셀 저장
      write_xlsx(as.data.frame(cor_matrix) %>% rownames_to_column("ML_Marker"), 
                 file.path(dir_imm, "9_ML_Markers_vs_TME_Correlation_Matrix.xlsx"))
    }
  }, error = function(e) message(" !! ML-TME Correlation Error: ", e$message))
  
  message("\n✅ [TME Deep Dive Patch] Successfully Executed and Saved in 4_Immune_Network!")
  
  ### ======================================================================================= ###
  ### [Module 4.G] Immunotherapy Response Prediction (T-cell Inflamed GEP Score)              ###
  ### [기능] Ayers et al.이 제시한 18-gene GEP 시그니처를 이용해 면역치료 반응성을 예측       ###
  ### ======================================================================================= ###
  message("\n### [Module 4.G] Immunotherapy Response Prediction (GEP Score) ###")
  
  tryCatch({
    # T-cell Inflamed GEP 18-gene signature (면역치료 반응성 대리지표)
    gep_genes_raw <- c("CCL5", "CD27", "CD274", "CD276", "CD8A", "CMKLR1", "CXCL9", "CXCR6", 
                       "HLA-DQA1", "HLA-DRB1", "HLA-E", "IDO1", "LAG3", "NKG7", "PDCD1LG2", 
                       "PSMB10", "STAT1", "TIGIT")
    
    valid_gep <- intersect(gep_genes_raw, rownames(expr))
    
    if(length(valid_gep) > 5) {
      # GEP 점수 계산 (정규화된 발현량의 평균)
      gep_expr <- t(scale(t(expr[valid_gep, ])))
      gep_score <- colMeans(gep_expr, na.rm=TRUE)
      
      df_gep <- data.frame(Sample = names(gep_score), GEP_Score = gep_score) %>%
        left_join(meta %>% dplyr::select(Sample, Group, OS_Time, OS_Status), by="Sample") %>%
        filter(Group %in% c("Normal", "Recurrence"))
      
      # 1. GEP Score 비교 Boxplot
      p_gep_box <- ggplot(df_gep, aes(x=Group, y=GEP_Score, fill=Group)) + 
        geom_boxplot(alpha=0.7, outlier.shape=NA) + geom_jitter(width=0.2, alpha=0.3, size=1) +
        scale_fill_manual(values=c("Normal"="#4DAF4A", "Recurrence"="#E41A1C")) +
        stat_compare_means(method="t.test", label="p.signif", size=6, label.x=1.5) +
        theme_bw() + labs(title="T-cell Inflamed GEP Score (Immunotherapy Proxy)", y="GEP Z-Score") +
        theme(legend.position="none", plot.title=element_text(face="bold"))
      
      save_plot_combo(p_gep_box, file.path(dir_imm, "10_Immunotherapy_GEP_Score_Boxplot"), w=5, h=6)
      
      # 2. ML 마커 발현량과 GEP Score의 상관관계 산점도 (가장 중요한 마커 1개 기준)
      top_ml_gene <- target_genes[1] # Script 8의 Clean Biomarker 1위
      if(top_ml_gene %in% rownames(expr)) {
        df_gep$Top_Marker_Expr <- as.numeric(expr[top_ml_gene, df_gep$Sample])
        df_gep_pri <- df_gep %>% filter(Group == "Recurrence")
        
        cor_res <- cor.test(df_gep_pri$Top_Marker_Expr, df_gep_pri$GEP_Score, method="pearson")
        
        p_gep_scatter <- ggplot(df_gep_pri, aes(x=Top_Marker_Expr, y=GEP_Score)) +
          geom_point(alpha=0.6, color="#377EB8", size=2) + geom_smooth(method="lm", color="red") +
          theme_bw() + 
          labs(title=paste("Correlation:", top_ml_gene, "vs Immunotherapy Response (GEP)"),
               subtitle=paste0("Pearson r = ", round(cor_res$estimate, 3), ", p = ", signif(cor_res$p.value, 3)),
               x=paste(top_ml_gene, "Expression (Log2 TPM)"), y="T-cell Inflamed GEP Score") +
          theme(plot.title=element_text(face="bold"))
        
        save_plot_combo(p_gep_scatter, file.path(dir_imm, paste0("11_", top_ml_gene, "_vs_GEP_Scatter")), w=6, h=6)
      }
    }
  }, error = function(e) message(" !! GEP Score Error: ", e$message))
  
  
  ### ======================================================================================= ###
  ### [Module 4.H] Immune Evasion Mechanism (Antigen Presentation via HLA Complex)            ###
  ### [기능] GBM이 면역세포를 회피하는 주된 방식인 MHC Class I / II 항원 제시 능력을 평가     ###
  ### ======================================================================================= ###
  message("\n### [Module 4.H] Antigen Presentation & Immune Evasion ###")
  
  tryCatch({
    # 주조직적합성복합체(MHC) 유전자 리스트
    hla_class_1 <- c("HLA-A", "HLA-B", "HLA-C", "B2M")
    hla_class_2 <- c("HLA-DPA1", "HLA-DPB1", "HLA-DQA1", "HLA-DQB1", "HLA-DRA", "HLA-DRB1")
    
    valid_hla1 <- intersect(hla_class_1, rownames(expr))
    valid_hla2 <- intersect(hla_class_2, rownames(expr))
    
    if(length(valid_hla1) > 0 && length(valid_hla2) > 0) {
      # HLA 발현 평균치 계산
      df_hla <- data.frame(Sample = colnames(expr)) %>%
        mutate(MHC_Class_I = colMeans(expr[valid_hla1, , drop=FALSE], na.rm=TRUE),
               MHC_Class_II = colMeans(expr[valid_hla2, , drop=FALSE], na.rm=TRUE)) %>%
        left_join(meta %>% dplyr::select(Sample, Group), by="Sample") %>%
        filter(Group %in% c("Normal", "Recurrence")) %>%
        pivot_longer(cols = c("MHC_Class_I", "MHC_Class_II"), names_to="MHC_Type", values_to="Expression")
      
      p_hla <- ggplot(df_hla, aes(x=MHC_Type, y=Expression, fill=Group)) +
        geom_boxplot(alpha=0.8, outlier.shape=NA) +
        scale_fill_manual(values=c("Normal"="#4DAF4A", "Recurrence"="#E41A1C")) +
        stat_compare_means(aes(group=Group), method="t.test", label="p.signif", label.y.npc="top") +
        theme_bw() + 
        labs(title="Antigen Presentation Machinery (Immune Evasion)", 
             x="MHC Complex Type", y="Mean Expression (Log2)") +
        theme(plot.title=element_text(face="bold"))
      
      save_plot_combo(p_hla, file.path(dir_imm, "12_Antigen_Presentation_HLA_Boxplot"), w=7, h=6)
    }
  }, error = function(e) message(" !! HLA Evasion Error: ", e$message))
  
  
  ### ======================================================================================= ###
  ### [Module 4.I] Exhaustion vs Cytotoxicity (T-Cell Functional State)                       ###
  ### [기능] ML 마커가 T세포의 '살상력(Cytotoxicity)'과 '탈진(Exhaustion)' 중 어디에 기여하는지 ###
  ### ======================================================================================= ###
  message("\n### [Module 4.I] T-Cell Functional State Tracking ###")
  
  tryCatch({
    # Cytotoxicity (살상력 - GZMA, GZMB, PRF1, IFNG) vs Exhaustion (탈진 - PD-1, TIM-3 등)
    cyto_genes <- intersect(c("GZMA", "GZMB", "PRF1", "IFNG", "GNLY"), rownames(expr))
    exh_genes  <- intersect(c("PDCD1", "HAVCR2", "LAG3", "TIGIT", "CTLA4"), rownames(expr))
    
    if(length(cyto_genes) > 1 && length(exh_genes) > 1) {
      cyto_score <- rowMeans(scale(t(expr[cyto_genes, ])), na.rm = TRUE)
      exh_score  <- rowMeans(scale(t(expr[exh_genes, ])), na.rm = TRUE)
      
      df_state <- data.frame(Sample = colnames(expr), Cytotoxicity = cyto_score, Exhaustion = exh_score) %>%
        left_join(meta %>% dplyr::select(Sample, Group), by="Sample") %>%
        filter(Group == "Recurrence")
      
      # 1. 2D State Density Plot
      p_state <- ggplot(df_state, aes(x=Cytotoxicity, y=Exhaustion)) +
        stat_density_2d(aes(fill = ..level..), geom = "polygon", alpha=0.5) +
        geom_point(alpha=0.4, size=1) +
        scale_fill_viridis_c(option="magma") +
        geom_hline(yintercept=0, linetype="dashed", color="white") +
        geom_vline(xintercept=0, linetype="dashed", color="white") +
        theme_bw() +
        labs(title="T-Cell State Landscape in Recurrent GBM", x="Cytolytic Activity (Z-Score)", y="T-Cell Exhaustion (Z-Score)")
      
      save_plot_combo(p_state, file.path(dir_imm, "13_TCell_Functional_State_Density"), w=7, h=6)
    }
  }, error = function(e) message(" !! T-Cell State Error: ", e$message))
  
  
  ### ======================================================================================= ###
  ### [Module 4.A.0] USER CONFIG + Auto Environment Detection (2-way / 3-way Compatible)     ###
  ### ======================================================================================= ###
  
  message("\n### [Module 4.A.0] Universal Immune Analysis Suite — Initializing ###")
  
  # ============================================================================
  # 1. 자동 환경 감지: 2-way vs 3-way (USER CONFIG보다 무조건 먼저 실행!)
  # ============================================================================
  group_levels_detected <- unique(as.character(meta$Group))
  group_levels_detected <- group_levels_detected[!is.na(group_levels_detected)]
  
  # 🚨 [핵심 교정] 조건문에서 사용하기 전에 is_3way를 최상단에서 먼저 정의합니다.
  is_3way <- "Recurrence" %in% group_levels_detected
  
  if("Recurrence" %in% group_levels_detected) {
    g_base <- "Normal"
    g_target <- "Recurrence"
    analysis_mode <- "2-Way Contrast (N vs R)"
    group_factor_levels <- c("Normal", "Primary", "Recurrence")
  } else {
    g_base <- group_levels_detected[1]
    g_target <- group_levels_detected[length(group_levels_detected)]
    analysis_mode <- "Auto-detected Mode"
  }
  
  message(sprintf("   [Auto-Detect] Mode: %s", analysis_mode))
  message(sprintf("   [Auto-Detect] Groups: %s", paste(group_levels_detected, collapse=", ")))
  
  # 비교 페어 자동 설정
  if(is_3way) {
    comp_pairs <- list(c("Normal", "Recurrence"),
                       c("Primary", "Recurrence"),
                       c("Normal", "Recurrence"))
    group_colors <- c("Normal"="#4DAF4A", "Primary"="#377EB8", "Recurrence"="#E41A1C")
    group_factor_levels <- c("Normal", "Primary", "Recurrence")
  } else {
    ref_group <- if("Normal" %in% group_levels_detected) "Normal" else group_levels_detected[1]
    target_group <- setdiff(group_levels_detected, ref_group)[1]
    
    comp_pairs <- list(c(ref_group, target_group))
    group_colors <- setNames(c("#4DAF4A", "#E41A1C"), c(ref_group, target_group))
    group_factor_levels <- c(ref_group, target_group)
  }
  message(sprintf("   [Auto-Detect] Comparison pairs: %d", length(comp_pairs)))
  
  # 메타 데이터 그룹 factor 정렬
  meta_analysis <- meta %>% 
    filter(Group %in% group_levels_detected) %>%
    mutate(Group = factor(Group, levels = group_factor_levels))
  
  # 출력 폴더 (기존 dir_imm 활용 + v2 하위)
  dir_imm_v2 <- file.path(dir_imm, "v2_Universal_Analysis")
  dir.create(dir_imm_v2, recursive = TRUE, showWarnings = FALSE)
  
  # 결과 저장용 글로벌 리스트
  universal_immune_results <- list()
  
  ### ======================================================================================= ###
  ### [Module 5] Clinical Nomogram & Calibration Curve (v36.2 복구)                         ###
  ### ======================================================================================= ###
  message("\n### [Module 5] Clinical Nomogram & Calibration Curve ###")
  tryCatch({                      # [FIX-TRY] try() 는 error= 인자가 없다 → 인자매칭 단계에서 즉시 중단
    library(rms)
    
    # 데이터 정제 및 스케일링
    nomo_dat <- pri_meta_risk %>% 
      filter(!is.na(OS_Time) & OS_Time > 0 & !is.na(OS_Status) & !is.na(Risk_Score)) %>%
      mutate(OS_Time_Yr = OS_Time / 365.25) %>%
      dplyr::select(OS_Time_Yr, OS_Status, Risk_Score, Age) %>%   # [FIX-NOMO] datadist 가 전부 NA 인 RFS_Time 등 무관한 열에서 중단 → 모델 열만
      na.omit()
    
    if(nrow(nomo_dat) > 20) {
      dd <- datadist(nomo_dat); options(datadist="dd")
      
      # Cox Proportional Hazards 모델 적합 (rms::cph)
      fit_cph <- cph(Surv(OS_Time_Yr, OS_Status) ~ Risk_Score + Age, data=nomo_dat, x=TRUE, y=TRUE, surv=TRUE,
                     time.inc = 1)   # [FIX-NOMO] calibrate() 는 time.inc 시점의 예측생존을 쓴다 → u = 1(년)과 일치
      
      # 1년 및 2년 생존 예측 노모그램
      surv_obj <- Survival(fit_cph)
      nom <- nomogram(fit_cph, fun=list(function(x) surv_obj(1, x), function(x) surv_obj(2, x)),
                      funlabel=c("1-Year Survival Probability", "2-Year Survival Probability"))
      
      save_base_plot(function() plot(nom), file.path(dir_nomo, "1_Clinical_Nomogram"), w=10, h=7)
      
      # Calibration Curve (1년 / 2년 교정 곡선)
      try({
        set.seed(123)   # [SEED] 결과 재현성 — 이 단계는 시드가 없어 앞단 코드가 바뀌면 값이 흔들렸다
        cal_1yr <- calibrate(fit_cph, u=1, cmethod="KM", m=max(10, floor(nrow(nomo_dat)/4)), B=300)   # [FIX-NOMO] "quantile" 은 rms 에 없는 값(hare/KM) → 예측 분위 그룹 방식인 KM
        save_base_plot(function() plot(cal_1yr, xlab="Nomogram-Predicted Probability", ylab="Observed Survival Probability", main="1-Year Calibration Curve"), 
                       file.path(dir_nomo, "2_Calibration_Curve_1Yr"), w=7, h=7)
      }, silent=TRUE)
      
      message("   ✅ Module 5 (Nomogram) Completed.")
    }
  }, error = function(e) message(" !! Nomogram Error: ", e$message))
  
  
  ### ======================================================================================= ###
  ### [Module 6] MR (v36.2) — [MR-OFF] 삭제됨
  ###   도구변수/결과가 없으면 rnorm() 목업 SNP 로 MR 을 수행하던 블록.
  ###   유전자와 무관한 예시 GWAS ID(ieu-b-2, ieu-b-40)를 사용했으므로 결과 자체가 무효.
  ### ======================================================================================= ###
  message("\n### [Module 6] MR (v36.2): 삭제됨 [MR-OFF] ###")
  
  
  ### ======================================================================================= ###
  ### [Module 9] Diagnostic Transition Bridge & Final Wrap-up (v36.2 복구)                    ###
  ### ======================================================================================= ###
  message("\n### [Module 9] Diagnostic Transition Bridge ###")
  tryCatch({                      # [FIX-TRY]
    # 학습된 1차/2차 ML 점수의 동적 변화를 시각화하여 진단적 전환 과정 증명
    bridge_dat <- data.frame(
      Sample = rownames(ml_dat),
      Group = ml_dat$Group
    )
    
    # [FIX-BRIDGE 261019o] 1차 · 2차 점수를 표본 ID 로 맞춘다 · 맞출 수 없으면 그림을 만들지 않는다 (난수로 채우지 않음)
    #   구: 길이만 같으면 그대로 붙였다 — 점수는 학습 메타 순서, bridge_dat 는 ml_dat(표본 이름 정렬) 순서라 점의 군 색이 다른 표본의 것이 됐고,
    #       길이가 다르면 runif() 난수로 채워 그림을 만들었다
    .br_id  <- function(v) gsub("\\.", "-", as.character(v))
    .br_ids <- if (exists("train_prepped")) .br_id(train_prepped$samples) else character()
    .br_pos <- match(.br_id(bridge_dat$Sample), .br_ids)
    .br_s1  <- if (exists("train_first")) train_first$score else NULL
    .br_s2  <- if (exists("train_bpwv_score")) train_bpwv_score else NULL
    bridge_dat$Score_1st_ML   <- if (length(.br_ids) && length(.br_s1) == length(.br_ids)) .br_s1[.br_pos] else NA_real_
    bridge_dat$Score_2nd_BPWV <- if (length(.br_ids) && length(.br_s2) == length(.br_ids)) .br_s2[.br_pos] else NA_real_
    .br_ok <- is.finite(bridge_dat$Score_1st_ML) & is.finite(bridge_dat$Score_2nd_BPWV)
    message(sprintf("   [FIX-BRIDGE] 1차 · 2차 점수를 표본 ID 로 맞춤: %d / %d 표본", sum(.br_ok), nrow(bridge_dat)))
    if (sum(.br_ok) < 10) stop("1차 · 2차 점수를 표본에 맞출 수 없음 — 그림 생략 (난수로 채우지 않음)")
    bridge_dat <- bridge_dat[.br_ok, , drop = FALSE]
    
    p_bridge <- ggplot(bridge_dat, aes(x=Score_1st_ML, y=Score_2nd_BPWV, color=Group)) +
      geom_point(alpha=0.7, size=2.5) +
      geom_density_2d(alpha=0.4) +
      scale_color_manual(values=c("Control"="#4DAF4A", "Case"="#E41A1C")) +
      theme_bw() +
      labs(title="Diagnostic Transition Bridge (1st ML vs 2nd tier)",
           x="1st ML Ensemble Probability", y="2nd tier top-20 score (equal weights)")
    
    save_plot_combo(p_bridge, file.path(bridge_dir, "Diagnostic_Transition_Bridge_Plot"), w=8, h=6)
    message("   ✅ Module 9 (Bridge) Completed.")
  }, error = function(e) message(" !! Bridge Error: ", e$message))
  
  message("\n--- 🎉 [MASTER v50.0] All Modules Executed & Synchronized Successfully! ---")
  
  # ============================================================================
  # 2. 🎛️ USER CONFIG (이제 is_3way를 정상적으로 사용할 수 있습니다)
  # ============================================================================
  RUN_QUANTISEQ_V2 <- TRUE    # ✅ quanTIseq 유지 (Uncharacterized cell 추정 — 핵심!)
  RUN_XCELL_V2     <- FALSE   # ⏸️ 기존 코드에서 이미 실행됨 + 경량화
  RUN_EPIC_V2      <- FALSE   # ⏸️ 기존 코드에서 이미 실행됨 + 경량화
  RUN_MCP          <- FALSE   # ⏸️ 시간 절약 (필요 시 재활성화)
  RUN_TIMER        <- FALSE   # ⏸️ 시간 절약 (필요 시 재활성화)
  RUN_CIBERSORT    <- TRUE    # 🆕 Moonerss/CIBERSORT (핵심 추가)
  
  TLS_SURVIVAL_TARGET <- if(is_3way) "Recurrence" else "Primary"
  RUN_TLS_ANALYSIS <- TRUE    # 🆕 TLS (Cabrita + Hallmark + 생존)
  RUN_CROSSTALK    <- TRUE    # 🆕 Macrophage-T cell Crosstalk
  # =====================================================================
  # [P-10] 그룹 라벨 및 경로 설정
  # pan-cancer 이식 시 이 블록만 바꾸면 되도록 상단에 모은다.
  #
  # 타 암종 매핑:
  #   Normal     ← Solid Tissue Normal (또는 GTEx)
  #   Primary    ← P0: 재발 사건 없음 + 최소 추적기간 충족
  #   Recurrence ← P1: PFI/DFI event = 1  (조직이 아니라 사건 기반)
  # =====================================================================
  GRP <- list(N = "Normal", P = "Primary", R = "Recurrence")
  CANCER_ID <- "TCGA-GBM"
  
  PATHS <- list(
    data   = data_dir,
    tourn  = tourn_dir,
    outdir = deliverables_dir
  )
  # ============================================================================
  
  # --- 자동 환경 감지: 2-way vs 3-way ---
  group_levels_detected <- unique(as.character(meta$Group))
  group_levels_detected <- group_levels_detected[!is.na(group_levels_detected)]
  
  is_3way <- "Recurrence" %in% group_levels_detected
  analysis_mode <- if(is_3way) "3-Way (N/P/R)" else "2-Way"
  
  message(sprintf("   [Auto-Detect] Mode: %s", analysis_mode))
  message(sprintf("   [Auto-Detect] Groups: %s", paste(group_levels_detected, collapse=", ")))
  
  # 비교 페어 자동 설정
  if(is_3way) {
    comp_pairs <- list(c("Normal", "Recurrence"),
                       c("Primary", "Recurrence"),
                       c("Normal", "Recurrence"))
    group_colors <- c("Normal"="#4DAF4A", "Primary"="#377EB8", "Recurrence"="#E41A1C")
    group_factor_levels <- c("Normal", "Primary", "Recurrence")
  } else {
    ref_group <- if("Normal" %in% group_levels_detected) "Normal" else group_levels_detected[1]
    target_group <- setdiff(group_levels_detected, ref_group)[1]
    
    comp_pairs <- list(c(ref_group, target_group))
    group_colors <- setNames(c("#4DAF4A", "#E41A1C"), c(ref_group, target_group))
    group_factor_levels <- c(ref_group, target_group)
  }
  
  message(sprintf("   [Auto-Detect] Comparison pairs: %d", length(comp_pairs)))
  
  # 메타 데이터 그룹 factor 정렬
  meta_analysis <- meta %>% 
    filter(Group %in% group_levels_detected) %>%
    mutate(Group = factor(Group, levels = group_factor_levels))
  
  # 출력 폴더 (기존 dir_imm 활용 + v2 하위)
  dir_imm_v2 <- file.path(dir_imm, "v2_Universal_Analysis")
  dir.create(dir_imm_v2, recursive = TRUE, showWarnings = FALSE)
  
  # 결과 저장용 글로벌 리스트
  universal_immune_results <- list()
  
  
  ### ======================================================================================= ###
  ### [Module 4.A.1] Multi-Engine Immune Deconvolution (5-Engine Edition)                    ###
  ### [엔진] xCell + EPIC + MCP-counter + TIMER + CIBERSORT (Moonerss)                       ###
  ### [참고] quanTIseq는 기존 Module 4.A에서 이미 실행됨 (Uncharacterized 추정 보존)         ###
  ### ======================================================================================= ###
  
  message("\n### [Module 4.A.1] Multi-Engine Deconvolution ###")
  
  # 비-면역 셀 필터링 리스트
  non_immune_cells <- c("uncharacterized cell", "otherCells", "Cancer_cells", 
                        "Stroma_cells", "MicroenvironmentScore", "StromaScore", 
                        "ImmuneScore", "Epithelial cells", "Endothelial cells",
                        "Adipocytes", "Astrocytes", "Fibroblasts", "Myocytes",
                        "Hepatocytes", "Neurons", "Smooth muscle", "Keratinocytes",
                        "Melanocytes", "Pericytes", "MSC", "Sebocytes", 
                        "Skeletal muscle", "Chondrocytes", "Osteoblast", 
                        "mv Endothelial cells", "ly Endothelial cells", "Preadipocytes",
                        "Endothelial cell", "Cancer associated fibroblast")
  
  # --- 엔진별 디콘볼루션 + 자동 시각화 함수 ---
  run_deconv_engine <- function(method_name, expr_mat, meta_df, out_dir, 
                                comp_pairs, group_colors, 
                                indications = NULL,
                                save_results = TRUE) {
    
    message(sprintf("\n   ▶ Running %s engine...", toupper(method_name)))
    
    result <- tryCatch({
      if(method_name == "timer" && !is.null(indications)) {
        imm_res <- deconvolute(pmax(as.matrix(2^expr_mat - 1), 0), 
                               method = method_name,
                               indications = indications) %>% as.data.frame()
      } else {
        imm_res <- deconvolute(pmax(as.matrix(2^expr_mat - 1), 0), method = method_name) %>% 
          as.data.frame()
      }
      
      if(nrow(imm_res) == 0) {
        message(sprintf("       %s returned empty result. Skipping.", method_name))
        return(NULL)
      }
      
      df_long <- imm_res %>% 
        pivot_longer(cols = -cell_type, names_to = "Sample", values_to = "Score") %>%
        left_join(meta_df %>% dplyr::select(Sample, Group), by = "Sample") %>% 
        filter(!is.na(Group))
      
      df_immune <- df_long %>% filter(!cell_type %in% non_immune_cells)
      df_other  <- df_long %>% filter(cell_type %in% non_immune_cells)
      
      # Stacked Barplot
      p_bar <- ggplot(df_immune, aes(x=Group, y=Score, fill=cell_type)) + 
        geom_bar(stat="identity", position="fill") + 
        scale_fill_viridis_d(option="turbo") + 
        theme_bw() + 
        labs(title = sprintf("Pure Immune Landscape (%s) — %s", 
                             toupper(method_name), analysis_mode),
             x = "Group", y = "Relative Fraction (Immune cells only)") +
        theme(legend.position = "right",
              legend.text = element_text(size = 7),
              legend.key.size = unit(0.4, "cm"),
              plot.title = element_text(face = "bold", size = 11))
      
      save_plot_combo(p_bar, file.path(out_dir, sprintf("1_%s_Barplot", toupper(method_name))), 
                      w = 10, h = 6)
      
      # 비면역 컴파트먼트 (quanTIseq, EPIC, xCell)
      if(method_name %in% c("quantiseq", "epic", "xcell") && nrow(df_other) > 0) {
        p_other <- ggplot(df_other, aes(x = Group, y = Score, fill = Group)) +
          geom_boxplot(alpha = 0.7, outlier.shape = NA) +
          geom_jitter(width = 0.2, alpha = 0.3, size = 0.8) +
          scale_fill_manual(values = group_colors) +
          facet_wrap(~cell_type, scales = "free_y") +
          stat_compare_means(comparisons = comp_pairs, 
                             method = "t.test", label = "p.signif") +
          theme_bw() +
          labs(title = sprintf("Non-Immune Compartment (%s)", toupper(method_name)),
               subtitle = "Tumor burden / Stromal indicator",
               y = "Cell Fraction") +
          theme(legend.position = "none", strip.text = element_text(face = "bold"))
        
        save_plot_combo(p_other, file.path(out_dir, sprintf("1B_%s_NonImmune_Boxplot", 
                                                            toupper(method_name))), 
                        w = 8, h = 6)
      }
      
      # --- Lollipop (Top 20 변화) [긴급 수정본] ---
      df_diff <- df_immune %>% 
        group_by(cell_type, Group) %>% 
        summarise(Mean = mean(Score, na.rm = TRUE), .groups = "drop") %>% 
        pivot_wider(names_from = Group, values_from = Mean)
      
      # 🚨 수정: 마지막 그룹을 자동으로 잡지 않고, Primary와 Normal을 명시적으로 지정
      available_cols <- colnames(df_diff)
      
      if("Recurrence" %in% available_cols && "Normal" %in% available_cols) {
        g_base <- "Normal"
        g_target <- "Recurrence"
      } else {
        # 만약 Primary나 Normal이 없는 특수 데이터셋일 경우만 기존 자동 로직 사용
        available_groups <- intersect(group_factor_levels, available_cols)
        g_base <- available_groups[1]
        g_target <- available_groups[length(available_groups)]
      }
      
      # 계산 및 시각화 진행 (이하 동일하지만 g_target/g_base를 위에서 잡은 값으로 사용)
      if(all(c(g_target, g_base) %in% colnames(df_diff))) {
        df_diff_plot <- df_diff %>% 
          mutate(Diff = .data[[g_target]] - .data[[g_base]]) %>% 
          filter(!is.na(Diff) & Diff != 0) %>%
          arrange(desc(abs(Diff))) %>% 
          head(20)
        
        if(nrow(df_diff_plot) > 0) {
          p_lolli <- ggplot(df_diff_plot, aes(x = reorder(cell_type, Diff), 
                                              y = Diff, color = Diff > 0)) + 
            geom_segment(aes(xend = reorder(cell_type, Diff), y = 0, yend = Diff), 
                         linewidth = 1.2) + 
            geom_point(size = 4) + 
            coord_flip() + 
            theme_bw() +
            scale_color_manual(values = c("TRUE" = "#E41A1C", "FALSE" = "#377EB8"),
                               name = sprintf("Increased in %s", g_target)) +
            labs(title = sprintf("Top Immune Changes (%s)", toupper(method_name)), 
                 subtitle = sprintf("%s vs %s", g_target, g_base), # ⬅️ 이제 Primary vs Normal로 나옵니다
                 x = "Cell Type", 
                 y = sprintf("Mean Difference (%s − %s)", g_target, g_base)) +
            theme(plot.title = element_text(face = "bold"),
                  axis.text.y = element_text(size = 9))
          
          save_plot_combo(p_lolli, 
                          file.path(out_dir, sprintf("2_%s_Lollipop", toupper(method_name))), 
                          w = 9, h = 7)
        }
      }
      
      # Key cells boxplot
      key_cells_universal <- c(
        "Macrophage M1", "Macrophages M1", "Macrophage_M1",
        "Macrophage M2", "Macrophages M2", "Macrophage_M2",
        "T cell regulatory (Tregs)", "Tregs", "Treg",
        "T cell CD8+", "T cells CD8", "CD8+ Tcell", "CD8+ T-cells", "T cell CD8",
        "T cell CD4+ (non-regulatory)", "T cells CD4", "CD4+ Tcell",
        "NK cell", "NK cells",
        "Neutrophil", "Neutrophils",
        "B cell", "B cells", "B-cells",
        "Dendritic cell", "Dendritic cells", "DC", "myeloid dendritic cell",
        "Monocyte", "Monocytes", "monocytic lineage"
      )
      
      df_key <- df_immune %>% filter(cell_type %in% key_cells_universal)
      
      if(nrow(df_key) > 0) {
        p_key <- ggplot(df_key, aes(x = Group, y = Score, fill = Group)) +
          geom_boxplot(alpha = 0.7, outlier.shape = NA) +
          geom_jitter(width = 0.2, alpha = 0.3, size = 0.6) +
          scale_fill_manual(values = group_colors) +
          facet_wrap(~cell_type, scales = "free_y", ncol = 4) +
          stat_compare_means(comparisons = comp_pairs, 
                             method = "t.test", label = "p.signif", size = 3) +
          theme_bw() +
          labs(title = sprintf("Key Immune Cells (%s)", toupper(method_name)),
               y = "Score") +
          theme(legend.position = "bottom",
                strip.text = element_text(size = 8, face = "bold"),
                axis.text.x = element_text(angle = 45, hjust = 1, size = 8))
        
        save_plot_combo(p_key, file.path(out_dir, sprintf("3_%s_KeyCells_Boxplot", 
                                                          toupper(method_name))), 
                        w = 12, h = 8)
      }
      
      if(save_results) {
        write_xlsx(imm_res, file.path(out_dir, 
                                      sprintf("0_%s_Raw_Results.xlsx", toupper(method_name))))
      }
      
      message(sprintf("       ✅ %s completed.", toupper(method_name)))
      return(imm_res)
      
    }, error = function(e) {
      message(sprintf("       ⚠️ %s error: %s", toupper(method_name), e$message))
      return(NULL)
    })
    
    return(result)
  }
  
  # --- 5-Engine 순차 실행 ---
  deconv_results <- list()
  
  if(RUN_QUANTISEQ_V2) {
    deconv_results$quantiseq <- run_deconv_engine(
      "quantiseq", expr, meta_analysis, dir_imm_v2, comp_pairs, group_colors)
  }
  
  if(RUN_XCELL_V2) {
    deconv_results$xcell <- run_deconv_engine(
      "xcell", expr, meta_analysis, dir_imm_v2, comp_pairs, group_colors)
  }
  
  if(RUN_EPIC_V2) {
    deconv_results$epic <- run_deconv_engine(
      "epic", expr, meta_analysis, dir_imm_v2, comp_pairs, group_colors)
  }
  
  if(RUN_MCP) {
    deconv_results$mcp_counter <- run_deconv_engine(
      "mcp_counter", expr, meta_analysis, dir_imm_v2, comp_pairs, group_colors)
  }
  
  if(RUN_TIMER) {
    timer_indications <- rep("gbm", ncol(expr))
    deconv_results$timer <- run_deconv_engine(
      "timer", expr, meta_analysis, dir_imm_v2, comp_pairs, group_colors,
      indications = timer_indications)
  }
  
  # --- CIBERSORT (Moonerss GitHub 우회 패키지) ---
  if(RUN_CIBERSORT) {
    message("\n   ▶ Running CIBERSORT (via Moonerss GitHub package)...")
    
    deconv_results$cibersort <- tryCatch({
      
      if(!requireNamespace("CIBERSORT", quietly = TRUE)) {
        stop("CIBERSORT 패키지가 설치되지 않았습니다. devtools::install_github('Moonerss/CIBERSORT')")
      }
      library(CIBERSORT)
      
      sig_matrix_path <- system.file("extdata", "LM22.txt", package = "CIBERSORT")
      
      # 발현 매트릭스를 임시 파일로 저장
      expr_linear <- pmax(as.matrix(2^expr - 1), 0)
      expr_for_cb <- data.frame(
        Gene_symbol = rownames(expr_linear),
        expr_linear,
        check.names = FALSE
      )
      
      temp_mixture_file <- file.path(tempdir(), "mixture_for_cibersort.txt")
      write.table(expr_for_cb, temp_mixture_file, 
                  sep = "\t", quote = FALSE, row.names = FALSE)
      
      # CIBERSORT 실행 (perm=100, RNA-seq용 QN=FALSE)
      set.seed(123)   # [SEED] 결과 재현성 — 이 단계는 시드가 없어 앞단 코드가 바뀌면 값이 흔들렸다
      cb_raw <- cibersort(sig_matrix = sig_matrix_path, 
                          mixture_file = temp_mixture_file,
                          perm = 100,
                          QN = FALSE)
      
      # 형식 변환 (immunedeconv 표준)
      cb_clean <- cb_raw[, !colnames(cb_raw) %in% c("P-value", "Correlation", "RMSE")]
      imm_cb <- t(cb_clean) %>% 
        as.data.frame() %>%
        rownames_to_column("cell_type")
      
      # 시각화
      df_long <- imm_cb %>% 
        pivot_longer(cols = -cell_type, names_to = "Sample", values_to = "Score") %>%
        left_join(meta_analysis %>% dplyr::select(Sample, Group), by = "Sample") %>% 
        filter(!is.na(Group))
      
      df_immune <- df_long %>% filter(!cell_type %in% non_immune_cells)
      
      # Stacked Barplot
      p_bar <- ggplot(df_immune, aes(x=Group, y=Score, fill=cell_type)) + 
        geom_bar(stat="identity", position="fill") + 
        scale_fill_viridis_d(option="turbo") + 
        theme_bw() + 
        labs(title = sprintf("Pure Immune Landscape (CIBERSORT) — %s", analysis_mode),
             x = "Group", y = "Relative Fraction (LM22 22-cell types)") +
        theme(legend.position = "right",
              legend.text = element_text(size = 7),
              legend.key.size = unit(0.4, "cm"),
              plot.title = element_text(face = "bold", size = 11))
      
      save_plot_combo(p_bar, file.path(dir_imm_v2, "1_CIBERSORT_Barplot"), w = 10, h = 6)
      
      # Lollipop
      df_diff <- df_immune %>% 
        group_by(cell_type, Group) %>% 
        summarise(Mean = mean(Score, na.rm = TRUE), .groups = "drop") %>% 
        pivot_wider(names_from = Group, values_from = Mean)
      
      available_groups <- intersect(group_factor_levels, colnames(df_diff))
      
      if(length(available_groups) >= 2) {
        g_base <- available_groups[1]
        g_target <- available_groups[length(available_groups)]
        
        df_diff <- df_diff %>% 
          mutate(Diff = .data[[g_target]] - .data[[g_base]]) %>% 
          filter(!is.na(Diff) & Diff != 0) %>%
          arrange(desc(abs(Diff))) %>% 
          head(20)
        
        if(nrow(df_diff) > 0) {
          p_lolli <- ggplot(df_diff, aes(x = reorder(cell_type, Diff), 
                                         y = Diff, color = Diff > 0)) + 
            geom_segment(aes(xend = reorder(cell_type, Diff), y = 0, yend = Diff), 
                         linewidth = 1.2) + 
            geom_point(size = 4) + 
            coord_flip() + 
            theme_bw() +
            scale_color_manual(values = c("TRUE" = "#E41A1C", "FALSE" = "#377EB8"),
                               name = sprintf("Increased in %s", g_target)) +
            labs(title = "Top Immune Changes (CIBERSORT)", 
                 subtitle = sprintf("%s vs %s — LM22 22-cell types", g_target, g_base),
                 x = "Cell Type", 
                 y = sprintf("Mean Difference (%s − %s)", g_target, g_base)) +
            theme(plot.title = element_text(face = "bold"),
                  axis.text.y = element_text(size = 9))
          
          save_plot_combo(p_lolli, file.path(dir_imm_v2, "2_CIBERSORT_Lollipop"), w = 9, h = 7)
        }
      }
      
      # Key cells boxplot
      key_cells_cb <- c("T cells CD8", "T cells CD4 memory resting", "T cells regulatory (Tregs)",
                        "Macrophages M0", "Macrophages M1", "Macrophages M2",
                        "B cells naive", "B cells memory", "NK cells resting", "NK cells activated",
                        "Dendritic cells resting", "Dendritic cells activated",
                        "Neutrophils", "Monocytes")
      
      df_key <- df_immune %>% filter(cell_type %in% key_cells_cb)
      
      if(nrow(df_key) > 0) {
        p_key <- ggplot(df_key, aes(x = Group, y = Score, fill = Group)) +
          geom_boxplot(alpha = 0.7, outlier.shape = NA) +
          geom_jitter(width = 0.2, alpha = 0.3, size = 0.6) +
          scale_fill_manual(values = group_colors) +
          facet_wrap(~cell_type, scales = "free_y", ncol = 4) +
          stat_compare_means(comparisons = comp_pairs, 
                             method = "t.test", label = "p.signif", size = 3) +
          theme_bw() +
          labs(title = "Key Immune Cells (CIBERSORT, LM22)",
               y = "Relative Score") +
          theme(legend.position = "bottom",
                strip.text = element_text(size = 8, face = "bold"),
                axis.text.x = element_text(angle = 45, hjust = 1, size = 8))
        
        save_plot_combo(p_key, file.path(dir_imm_v2, "3_CIBERSORT_KeyCells_Boxplot"), 
                        w = 12, h = 8)
      }
      
      # P-value, RMSE 별도 저장
      cb_quality <- as.data.frame(cb_raw[, c("P-value", "Correlation", "RMSE")]) %>% 
        rownames_to_column("Sample")
      write_xlsx(list(Cell_Fractions = imm_cb, 
                      Quality_Metrics = cb_quality),
                 file.path(dir_imm_v2, "0_CIBERSORT_Raw_Results.xlsx"))
      
      message(sprintf("       ✅ CIBERSORT completed. Mean P-val: %.3f", 
                      mean(cb_raw[, "P-value"], na.rm = TRUE)))
      
      imm_cb
      
    }, error = function(e) {
      message(sprintf("       ⚠️ CIBERSORT error: %s", e$message))
      NULL
    })
  }
  
  # --- Cross-engine concordance ---
  if(length(deconv_results) >= 2) {
    message("\n   ▶ Cross-engine concordance analysis...")
    
    cell_mapping <- list(
      "M1" = c("Macrophages M1", "Macrophage M1", "Macrophages_M1", "Macrophage_M1"),
      "M2" = c("Macrophages M2", "Macrophage M2", "Macrophages_M2", "Macrophage_M2"),
      "Treg" = c("Tregs", "T cells regulatory (Tregs)", "T cell regulatory (Tregs)", "Treg"),
      "CD8" = c("T cells CD8", "T cell CD8+", "CD8+ Tcell", "CD8+ T-cells", "T cell CD8"),
      "CD4" = c("T cells CD4 memory resting", "T cell CD4+ (non-regulatory)", "CD4+ Tcell"),
      "NK" = c("NK cells", "NK cell", "NK cells resting"),
      "B_cell" = c("B cells", "B cells naive", "B cell", "B-cells")
    )
    
    consensus_df <- data.frame()
    
    for(cell_label in names(cell_mapping)) {
      aliases <- cell_mapping[[cell_label]]
      
      engine_names <- names(deconv_results)
      engine_names <- engine_names[!sapply(deconv_results[engine_names], is.null)]
      
      if(length(engine_names) < 2) next
      
      for(i in 1:(length(engine_names)-1)) {
        for(j in (i+1):length(engine_names)) {
          eng1 <- engine_names[i]; eng2 <- engine_names[j]
          
          cell1 <- intersect(aliases, deconv_results[[eng1]]$cell_type)[1]
          cell2 <- intersect(aliases, deconv_results[[eng2]]$cell_type)[1]
          
          if(is.na(cell1) || is.na(cell2)) next
          
          common_samples <- intersect(colnames(deconv_results[[eng1]])[-1],
                                      colnames(deconv_results[[eng2]])[-1])
          if(length(common_samples) < 10) next
          
          v1 <- as.numeric(deconv_results[[eng1]][deconv_results[[eng1]]$cell_type == cell1, 
                                                  common_samples])
          v2 <- as.numeric(deconv_results[[eng2]][deconv_results[[eng2]]$cell_type == cell2, 
                                                  common_samples])
          
          r_val <- tryCatch(cor(v1, v2, use = "complete.obs"),
                            error = function(e) NA)
          
          consensus_df <- rbind(consensus_df, 
                                data.frame(Cell = cell_label,
                                           Engine_1 = eng1,
                                           Engine_2 = eng2,
                                           Pearson_r = round(r_val, 3),
                                           Concordance = ifelse(is.na(r_val), "NA",
                                                                ifelse(r_val > 0.5, "Strong",
                                                                       ifelse(r_val > 0.3, "Moderate", "Weak")))))
        }
      }
    }
    
    if(nrow(consensus_df) > 0) {
      write_xlsx(consensus_df, file.path(dir_imm_v2, "4_Engine_Concordance.xlsx"))
      
      if(nrow(consensus_df) >= 4) {
        p_concord <- ggplot(consensus_df, 
                            aes(x = paste(Engine_1, Engine_2, sep = "\nvs "),
                                y = Cell, fill = Pearson_r)) +
          geom_tile(color = "white", linewidth = 0.5) +
          geom_text(aes(label = round(Pearson_r, 2)), size = 3, fontface = "bold") +
          scale_fill_gradient2(low = "#377EB8", mid = "white", high = "#E41A1C",
                               midpoint = 0, limits = c(-1, 1), name = "Pearson r") +
          theme_minimal() +
          labs(title = sprintf("Cross-Engine Concordance (%d engines)", 
                               length(deconv_results) - sum(sapply(deconv_results, is.null))),
               subtitle = "Pearson correlation across deconvolution methods",
               x = "Engine Pair", y = "Cell Type") +
          theme(axis.text.x = element_text(size = 8, angle = 30, hjust = 1),
                plot.title = element_text(face = "bold"))
        
        save_plot_combo(p_concord, file.path(dir_imm_v2, "4_Concordance_Heatmap"), 
                        w = 10, h = 6)
      }
      
      message(sprintf("       ✅ Concordance: %d cell-engine pairs analyzed.", nrow(consensus_df)))
    }
  }
  
  universal_immune_results$deconvolution <- deconv_results
  message("✅ Module 4.A.1 completed.")
  
  
  ### ======================================================================================= ###
  ### [Module 4.A.2] Tertiary Lymphoid Structure (TLS) Analysis                              ###
  ### [Sig 1] Cabrita 2020: 12-chemokine TLS signature                                       ###
  ### [Sig 2] TLS Hallmark: B-cell, T-cell, follicular DC genes                              ###
  ### [Output] TLS score by group + 생존 분석 (TLS High vs Low)                              ###
  ### ======================================================================================= ###
  
  if(RUN_TLS_ANALYSIS) {
    message("\n### [Module 4.A.2] Tertiary Lymphoid Structure (TLS) Analysis ###")
    
    tryCatch({
      # Cabrita 2020 12-chemokine signature
      tls_chemokine_sig <- c("CCL2", "CCL3", "CCL4", "CCL5", "CCL8", "CCL18", 
                             "CCL19", "CCL21", "CXCL9", "CXCL10", "CXCL11", "CXCL13")
      
      # Hallmark TLS genes
      tls_hallmark_sig <- list(
        B_cell_zone   = c("CD19", "MS4A1", "CD79A", "CD79B", "CR2", "FCRL4", "TCL1A"),
        T_cell_zone   = c("CD3D", "CD3E", "CD3G", "CD8A", "CD4", "CCR7", "SELL"),
        Follicular_DC = c("CXCL13", "CR1", "CR2", "FCAMR", "VCAM1"),
        Germinal_Cntr = c("AICDA", "BCL6", "MEF2B", "POU2AF1"),
        HEV_Endothel  = c("MADCAM1", "PECAM1", "GLYCAM1", "CCL21")
      )
      
      tls_chemo_valid <- intersect(tls_chemokine_sig, rownames(expr))
      
      if(length(tls_chemo_valid) >= 6) {
        
        # Signature 1: Chemokine score
        tls_chemo_expr <- expr[tls_chemo_valid, ]
        tls_chemo_score <- colMeans(scale(t(tls_chemo_expr)), na.rm = TRUE)
        
        df_tls <- data.frame(
          Sample = names(tls_chemo_score),
          TLS_Chemokine_Score = tls_chemo_score
        )
        
        # Signature 2: Hallmark ssGSEA
        tls_hall_valid <- lapply(tls_hallmark_sig, function(g) intersect(g, rownames(expr)))
        tls_hall_valid <- tls_hall_valid[lengths(tls_hall_valid) >= 2]
        
        if(length(tls_hall_valid) > 0) {
          if(packageVersion("GSVA") >= "1.50.0") {
            param_tls <- ssgseaParam(as.matrix(expr), tls_hall_valid)
            tls_hall_res <- gsva(param_tls)
          } else {
            tls_hall_res <- gsva(as.matrix(expr), tls_hall_valid, 
                                 method = "ssgsea", kcdf = "Gaussian", verbose = FALSE)
          }
          
          tls_hallmark_score <- colMeans(tls_hall_res, na.rm = TRUE)
          df_tls$TLS_Hallmark_Score <- tls_hallmark_score[df_tls$Sample]
          
          df_tls_full <- df_tls %>% 
            left_join(t(tls_hall_res) %>% as.data.frame() %>% rownames_to_column("Sample"),
                      by = "Sample")
        } else {
          df_tls_full <- df_tls
        }
        
        df_tls_full <- df_tls_full %>%
          left_join(meta_analysis %>% dplyr::select(Sample, Group, OS_Time, OS_Status), 
                    by = "Sample") %>%
          filter(!is.na(Group))
        
        write_xlsx(df_tls_full, file.path(dir_imm_v2, "5_TLS_Scores_Full.xlsx"))
        
        # Visualization 1: TLS Chemokine
        p_tls_chemo <- ggplot(df_tls_full, aes(x = Group, y = TLS_Chemokine_Score, fill = Group)) +
          geom_violin(alpha = 0.5, color = NA) +
          geom_boxplot(width = 0.2, fill = "white", outlier.shape = NA) +
          geom_jitter(width = 0.1, alpha = 0.3, size = 0.8) +
          scale_fill_manual(values = group_colors) +
          stat_compare_means(comparisons = comp_pairs, 
                             method = "t.test", label = "p.signif") +
          theme_bw() +
          labs(title = "TLS Chemokine Signature (Cabrita 2020)",
               subtitle = sprintf("12-gene chemokine score — %s", analysis_mode),
               x = "Group", y = "TLS Chemokine Score (Z-score)") +
          theme(legend.position = "none",
                plot.title = element_text(face = "bold"))
        
        save_plot_combo(p_tls_chemo, file.path(dir_imm_v2, "5A_TLS_Chemokine_Boxplot"), 
                        w = 7, h = 6)
        
        # Visualization 2: TLS Hallmark
        if("TLS_Hallmark_Score" %in% colnames(df_tls_full)) {
          df_tls_long <- df_tls_full %>%
            dplyr::select(Sample, Group, all_of(names(tls_hall_valid))) %>%
            pivot_longer(cols = -c(Sample, Group), 
                         names_to = "TLS_Component", values_to = "Score")
          
          p_tls_hall <- ggplot(df_tls_long, aes(x = Group, y = Score, fill = Group)) +
            geom_boxplot(alpha = 0.7, outlier.shape = NA) +
            geom_jitter(width = 0.2, alpha = 0.3, size = 0.6) +
            scale_fill_manual(values = group_colors) +
            facet_wrap(~TLS_Component, scales = "free_y", ncol = 3) +
            stat_compare_means(comparisons = comp_pairs, 
                               method = "t.test", label = "p.signif", size = 3) +
            theme_bw() +
            labs(title = "TLS Hallmark Components (5 signatures)",
                 subtitle = sprintf("B/T cell zones, FDC, GC, HEV — %s", analysis_mode),
                 y = "ssGSEA Score") +
            theme(legend.position = "bottom",
                  strip.text = element_text(face = "bold", size = 9))
          
          save_plot_combo(p_tls_hall, file.path(dir_imm_v2, "5B_TLS_Hallmark_Components"), 
                          w = 11, h = 8)
        }
        
        # Survival analysis: TLS High vs Low
        df_surv_tls <- df_tls_full %>%
          filter(Group == TLS_SURVIVAL_TARGET, 
                 !is.na(OS_Time), OS_Time > 0, !is.na(OS_Status)) %>%
          mutate(OS_Time = as.numeric(as.character(OS_Time)),
                 OS_Status = as.numeric(as.character(OS_Status)))
        
        if(nrow(df_surv_tls) > 10) {
          cut_chemo <- median(df_surv_tls$TLS_Chemokine_Score, na.rm = TRUE)
          df_surv_tls$TLS_Strata <- factor(
            ifelse(df_surv_tls$TLS_Chemokine_Score > cut_chemo, "TLS High", "TLS Low"),
            levels = c("TLS Low", "TLS High")
          )
          
          fit_tls <- survfit(Surv(OS_Time, OS_Status) ~ TLS_Strata, data = df_surv_tls)
          
          p_tls_km <- ggsurvplot(fit_tls, data = df_surv_tls, pval = TRUE,
                                 palette = c("TLS Low" = "#377EB8", "TLS High" = "#E41A1C"),
                                 title = sprintf("Survival by TLS Score (%s cohort)", 
                                                 TLS_SURVIVAL_TARGET),
                                 ggtheme = theme_bw(),
                                 risk.table = TRUE,
                                 risk.table.height = 0.25)
          
          save_base_plot(function() print(p_tls_km), 
                         file.path(dir_imm_v2, "5C_TLS_Survival_KM_Plot"), w = 7, h = 8)
          
          # Top ML Winner vs TLS scatter (하드코딩 제거 및 자동화)
          top_marker <- target_genes[1]
          if(!is.na(top_marker) && top_marker %in% rownames(expr)) {
            df_surv_tls$TopMarker_Expr <- as.numeric(expr[top_marker, df_surv_tls$Sample])
            
            cor_tls_top <- cor.test(df_surv_tls$TopMarker_Expr, 
                                    df_surv_tls$TLS_Chemokine_Score)
            
            p_tls_top <- ggplot(df_surv_tls, 
                                aes(x = TopMarker_Expr, y = TLS_Chemokine_Score)) +
              geom_point(alpha = 0.6, color = "#4981BF", size = 2) +
              geom_smooth(method = "lm", color = "red", se = TRUE) +
              theme_bw() +
              labs(title = sprintf("%s vs TLS Score", top_marker),
                   subtitle = sprintf("Pearson r = %.3f, p = %.2e", 
                                      cor_tls_top$estimate, cor_tls_top$p.value),
                   x = sprintf("%s Expression (Log2 TPM)", top_marker),
                   y = "TLS Chemokine Score") +
              theme(plot.title = element_text(face = "bold"))
            
            save_plot_combo(p_tls_top, file.path(dir_imm_v2, paste0("5D_", top_marker, "_vs_TLS_Scatter")), 
                            w = 6, h = 6)
          }
        }
        
        universal_immune_results$tls <- df_tls_full
        message(sprintf("       ✅ TLS analysis: %d chemokine genes, %d hallmark sigs", 
                        length(tls_chemo_valid), length(tls_hall_valid)))
      } else {
        message(sprintf("       ⚠️ Insufficient TLS chemokine genes (%d/%d). Skipping.",
                        length(tls_chemo_valid), length(tls_chemokine_sig)))
      }
      
    }, error = function(e) message(sprintf("       ⚠️ TLS Error: %s", e$message)))
  }
  
  
  ### ======================================================================================= ###
  ### [Module 4.A.3] Macrophage-T cell Crosstalk Analysis                                    ###
  ### [Targets] Top 6 ML winners (하드코딩 제거)                                              ###
  ### ======================================================================================= ###
  
  if(RUN_CROSSTALK) {
    message("\n### [Module 4.A.3] Macrophage-T cell Crosstalk Analysis ###")
    
    tryCatch({
      # 분석 타겟 (Top 6 ML winners 자동 할당)
      crosstalk_targets <- target_genes[1:min(6, length(target_genes))]
      crosstalk_targets <- intersect(crosstalk_targets, rownames(expr))
      
      message(sprintf("   Targets: %s", paste(crosstalk_targets, collapse = ", ")))
      
      # 면역세포 타입 마커
      immune_markers <- list(
        M1_TAM       = c("NOS2", "IRF5", "PTGS2", "IL1B", "STAT1"),
        M2_TAM       = c("CD163", "MRC1", "ARG1", "VSIG4", "MS4A4A", "IL10"),
        Treg         = c("FOXP3", "IL2RA", "CTLA4", "IKZF2", "TNFRSF18"),
        CD8_Effector = c("CD8A", "CD8B", "GZMB", "PRF1", "IFNG", "GNLY"),
        CD8_Exhaust  = c("PDCD1", "HAVCR2", "LAG3", "TIGIT", "CXCL13", "TOX"),
        MDSC         = c("S100A8", "S100A9", "CXCR2", "CD33", "ITGAM"),
        DC           = c("CD1A", "CD1C", "ITGAX", "LAMP3", "CCR7"),
        NK           = c("NKG7", "GNLY", "KLRD1", "FCGR3A", "NCAM1")
      )
      
      immune_markers_valid <- lapply(immune_markers, function(g) intersect(g, rownames(expr)))
      immune_markers_valid <- immune_markers_valid[lengths(immune_markers_valid) >= 2]
      
      # ssGSEA로 cell type별 점수
      if(packageVersion("GSVA") >= "1.50.0") {
        param_ct <- ssgseaParam(as.matrix(expr), immune_markers_valid)
        celltype_scores <- gsva(param_ct)
      } else {
        celltype_scores <- gsva(as.matrix(expr), immune_markers_valid, 
                                method = "ssgsea", kcdf = "Gaussian", verbose = FALSE)
      }
      
      # 분석 그룹 (Primary 또는 첫 번째 타겟 그룹)
      target_grp <- if("Recurrence" %in% group_factor_levels) "Recurrence" else group_factor_levels[1]
      target_samples <- meta_analysis %>% filter(Group == target_grp) %>% pull(Sample)
      target_samples <- intersect(target_samples, colnames(expr))
      
      target_expr <- expr[crosstalk_targets, target_samples, drop = FALSE]
      target_celltype <- celltype_scores[, target_samples, drop = FALSE]
      
      # === 분석 1: 마커-면역세포 상관관계 ===
      message("   ▶ Analysis 1: Marker vs Immune Cell Correlation...")
      
      cor_matrix <- matrix(NA, 
                           nrow = length(crosstalk_targets),
                           ncol = nrow(target_celltype),
                           dimnames = list(crosstalk_targets, rownames(target_celltype)))
      p_matrix <- cor_matrix
      
      for(g in crosstalk_targets) {
        for(ct in rownames(target_celltype)) {
          cor_test <- tryCatch(cor.test(as.numeric(target_expr[g, ]),
                                        as.numeric(target_celltype[ct, ])),
                               error = function(e) NULL)
          if(!is.null(cor_test)) {
            cor_matrix[g, ct] <- cor_test$estimate
            p_matrix[g, ct] <- cor_test$p.value
          }
        }
      }
      
      sig_matrix <- ifelse(p_matrix < 0.001, "***",
                           ifelse(p_matrix < 0.01,  "**",
                                  ifelse(p_matrix < 0.05,  "*", "")))
      
      pdf(file.path(dir_imm_v2, "6A_Crosstalk_Correlation_Heatmap.pdf"), width = 10, height = 6)
      pheatmap(cor_matrix, 
               color = colorRampPalette(c("#377EB8", "white", "#E41A1C"))(100),
               breaks = seq(-1, 1, length.out = 101),
               cluster_rows = FALSE, cluster_cols = TRUE,
               display_numbers = matrix(sprintf("%.2f%s", cor_matrix, sig_matrix),
                                        nrow = nrow(cor_matrix)),
               number_color = "black", fontsize_number = 8,
               main = sprintf("Marker-Immune Cell Crosstalk (%s cohort)\n(* p<0.05, ** p<0.01, *** p<0.001)", 
                              target_grp))
      dev.off()
      
      jpeg(file.path(dir_imm_v2, "6A_Crosstalk_Correlation_Heatmap.jpg"), 
           width = 10*300, height = 6*300, res = 300)
      pheatmap(cor_matrix, 
               color = colorRampPalette(c("#377EB8", "white", "#E41A1C"))(100),
               breaks = seq(-1, 1, length.out = 101),
               cluster_rows = FALSE, cluster_cols = TRUE,
               display_numbers = matrix(sprintf("%.2f%s", cor_matrix, sig_matrix),
                                        nrow = nrow(cor_matrix)),
               number_color = "black", fontsize_number = 8,
               main = sprintf("Marker-Immune Cell Crosstalk (%s cohort)", target_grp))
      dev.off()
      
      cor_df_export <- as.data.frame(cor_matrix) %>% rownames_to_column("Marker")
      p_df_export <- as.data.frame(p_matrix) %>% rownames_to_column("Marker")
      write_xlsx(list(Correlation = cor_df_export, P_value = p_df_export),
                 file.path(dir_imm_v2, "6A_Crosstalk_Correlation_Stats.xlsx"))
      
      # === 분석 2: Ligand-Receptor Pairs ===
      message("   ▶ Analysis 2: Ligand-Receptor Pair Analysis...")
      
      lr_pairs <- list(
        "PDL1_PD1"     = c("CD274", "PDCD1"),
        "PDL2_PD1"     = c("PDCD1LG2", "PDCD1"),
        "B7_CTLA4"     = c("CD86", "CTLA4"),
        "B7H3_CTLA4"   = c("CD276", "CTLA4"),
        "Galectin9_TIM3" = c("LGALS9", "HAVCR2"),
        "MHCII_LAG3"   = c("HLA-DRA", "LAG3"),
        "CCL5_CCR5"    = c("CCL5", "CCR5"),
        "CXCL12_CXCR4" = c("CXCL12", "CXCR4"),
        "TGFB1_TGFBR2" = c("TGFB1", "TGFBR2"),
        "IL10_IL10R"   = c("IL10", "IL10RA")
      )
      
      lr_results <- data.frame()
      
      for(pair_name in names(lr_pairs)) {
        ligand <- lr_pairs[[pair_name]][1]
        receptor <- lr_pairs[[pair_name]][2]
        
        if(!ligand %in% rownames(expr) || !receptor %in% rownames(expr)) next
        
        lr_score <- sqrt(as.numeric(expr[ligand, target_samples]) * 
                           as.numeric(expr[receptor, target_samples]))
        
        for(g in crosstalk_targets) {
          cor_test <- tryCatch(cor.test(as.numeric(target_expr[g, ]), lr_score),
                               error = function(e) NULL)
          if(!is.null(cor_test)) {
            lr_results <- rbind(lr_results, data.frame(
              Marker = g,
              LR_Pair = pair_name,
              Ligand = ligand,
              Receptor = receptor,
              Pearson_r = round(cor_test$estimate, 3),
              P_value = signif(cor_test$p.value, 3),
              Significance = ifelse(cor_test$p.value < 0.001, "***",
                                    ifelse(cor_test$p.value < 0.01, "**",
                                           ifelse(cor_test$p.value < 0.05, "*", "ns")))
            ))
          }
        }
      }
      
      if(nrow(lr_results) > 0) {
        write_xlsx(lr_results, file.path(dir_imm_v2, "6B_LigandReceptor_Pairs.xlsx"))
        
        lr_wide <- lr_results %>% 
          dplyr::select(Marker, LR_Pair, Pearson_r) %>%
          pivot_wider(names_from = LR_Pair, values_from = Pearson_r) %>%
          column_to_rownames("Marker") %>%
          as.matrix()
        
        lr_p_wide <- lr_results %>% 
          dplyr::select(Marker, LR_Pair, P_value) %>%
          pivot_wider(names_from = LR_Pair, values_from = P_value) %>%
          column_to_rownames("Marker") %>%
          as.matrix()
        
        lr_sig_matrix <- ifelse(lr_p_wide < 0.001, "***",
                                ifelse(lr_p_wide < 0.01,  "**",
                                       ifelse(lr_p_wide < 0.05,  "*", "")))
        
        pdf(file.path(dir_imm_v2, "6B_LigandReceptor_Heatmap.pdf"), width = 11, height = 5)
        pheatmap(lr_wide,
                 color = colorRampPalette(c("#377EB8", "white", "#E41A1C"))(100),
                 breaks = seq(-1, 1, length.out = 101),
                 cluster_rows = FALSE, cluster_cols = TRUE,
                 display_numbers = matrix(sprintf("%.2f%s", lr_wide, lr_sig_matrix),
                                          nrow = nrow(lr_wide)),
                 number_color = "black", fontsize_number = 8,
                 main = sprintf("Marker - Ligand:Receptor Crosstalk (%s)", target_grp))
        dev.off()
        
        jpeg(file.path(dir_imm_v2, "6B_LigandReceptor_Heatmap.jpg"), 
             width = 11*300, height = 5*300, res = 300)
        pheatmap(lr_wide,
                 color = colorRampPalette(c("#377EB8", "white", "#E41A1C"))(100),
                 breaks = seq(-1, 1, length.out = 101),
                 cluster_rows = FALSE, cluster_cols = TRUE,
                 display_numbers = matrix(sprintf("%.2f%s", lr_wide, lr_sig_matrix),
                                          nrow = nrow(lr_wide)),
                 number_color = "black", fontsize_number = 8,
                 main = sprintf("Marker - Ligand:Receptor Crosstalk (%s)", target_grp))
        dev.off()
      }
      
      # === 분석 3: Top ML Winner 핵심 산점도 ===
      top_marker <- crosstalk_targets[1]
      if(!is.na(top_marker) && top_marker %in% rownames(target_expr)) {
        message(sprintf("   ▶ Analysis 3: %s-Centered Scatter Plots...", top_marker))
        
        key_axes <- c("M2_TAM", "Treg", "CD8_Exhaust")
        key_axes <- intersect(key_axes, rownames(target_celltype))
        
        if(length(key_axes) > 0) {
          scatter_plots <- list()
          
          for(axis in key_axes) {
            df_scatter <- data.frame(
              Sample = target_samples,
              TopMarker = as.numeric(target_expr[top_marker, ]),
              CellScore = as.numeric(target_celltype[axis, ])
            )
            
            cor_res <- cor.test(df_scatter$TopMarker, df_scatter$CellScore)
            
            p <- ggplot(df_scatter, aes(x = TopMarker, y = CellScore)) +
              geom_point(alpha = 0.6, color = "#4981BF", size = 2) +
              geom_smooth(method = "lm", color = "red", se = TRUE) +
              theme_bw() +
              labs(title = sprintf("%s vs %s", top_marker, axis),
                   subtitle = sprintf("r = %.3f, p = %.2e", 
                                      cor_res$estimate, cor_res$p.value),
                   x = sprintf("%s Expression", top_marker),
                   y = sprintf("%s Score (ssGSEA)", axis)) +
              theme(plot.title = element_text(face = "bold", size = 9))
            
            scatter_plots[[axis]] <- p
          }
          
          if(length(scatter_plots) > 0) {
            p_combined <- wrap_plots(scatter_plots, ncol = length(scatter_plots))
            save_plot_combo(p_combined, 
                            file.path(dir_imm_v2, paste0("6C_", top_marker, "_Crosstalk_Scatter")), 
                            w = 5 * length(scatter_plots), h = 5)
          }
        }
      }
      
      universal_immune_results$crosstalk <- list(
        correlation = cor_matrix,
        pvalue = p_matrix,
        lr_pairs = lr_results
      )
      
      message("       ✅ Crosstalk analysis completed.")
      
    }, error = function(e) {
      message(sprintf("       ⚠️ Crosstalk Error: %s", e$message))
    })
  }
  
  ### ======================================================================================= ###
  ### [Module 4.A.5] Marker-Centric Immune Correlation Panel (Top 20 × 22 Cells)              ###
  ### [기능] BPWV-28 우승 마커 20개가 22개 면역세포와 어떻게 연관되는지 — 3 궤적 자동 비교   ###
  ### [의존] target_genes (Clean Biomarkers from Paradox Filter)                              ###
  ###        deconv_results$cibersort (Module 4.A.1에서 생성됨)                               ###
  ### ======================================================================================= ###
  
  message("\n### [Module 4.A.5] Marker-Centric Immune Correlation Panel ###")
  
  tryCatch({
    # 1. BPWV-28 마스터 랭킹에서 상위 20개 추출
    master_file <- file.path(adv_dir, "3_ML_Tournament", "00_FINAL_META_MASTER_RANKING.xlsx")
    
    if(file.exists(master_file)) {
      master_df <- read_excel(master_file)
      top_20_markers <- master_df %>% head(20) %>% pull(Gene)
      message(sprintf("   -> Loaded 2nd-tier Top 20 markers from Master Ranking"))
    } else {
      # 폴백: Clean Biomarkers 상위 20개
      top_20_markers <- target_genes[1:min(20, length(target_genes))]
      message(sprintf("   -> Master Ranking not found. Using Clean Biomarkers Top 20"))
    }
    
    top_20_markers <- intersect(top_20_markers, rownames(expr))
    
    if(length(top_20_markers) < 5) {
      message("   !! Too few markers available. Skipping module.")
    } else {
      
      # 2. CIBERSORT 결과 로드 (Module 4.A.1에서 생성됨)
      cb_data <- NULL
      if(!is.null(deconv_results$cibersort)) {
        cb_data <- deconv_results$cibersort
        message("   -> Using CIBERSORT result from Module 4.A.1")
      } else {
        cb_file <- file.path(dir_imm_v2, "0_CIBERSORT_Raw_Results.xlsx")
        if(file.exists(cb_file)) {
          cb_data <- read_excel(cb_file, sheet = "Cell_Fractions")
          message("   -> Loaded CIBERSORT from saved file")
        }
      }
      
      if(is.null(cb_data)) {
        message("   !! CIBERSORT data not available. Skipping module.")
      } else {
        
        cb_mat <- cb_data %>% column_to_rownames("cell_type") %>% as.matrix() %>% t()
        
        # 3. 출력 폴더 생성
        out_marker_panel <- file.path(dir_imm_v2, "Marker_Centric_Immune_Panel")
        dir.create(out_marker_panel, recursive = TRUE, showWarnings = FALSE)
        
        # 4. 궤적 정의 (2-way / 3-way 자동 대응)
        if(is_3way) {
          trajectories <- list(
            NvP = meta_analysis %>% filter(Group %in% c("Normal", "Primary")) %>% pull(Sample),
            NvR = meta_analysis %>% filter(Group %in% c("Normal", "Recurrence")) %>% pull(Sample),
            PvR = meta_analysis %>% filter(Group %in% c("Primary", "Recurrence")) %>% pull(Sample)
          )
        } else {
          trajectories <- list(
            Full = meta_analysis %>% pull(Sample)
          )
        }
        
        # 5. 각 궤적별 상관 분석
        cor_results_all <- list()
        
        for(traj_name in names(trajectories)) {
          samples <- intersect(trajectories[[traj_name]], 
                               intersect(colnames(expr), rownames(cb_mat)))
          
          if(length(samples) < 10) {
            message(sprintf("   !! [%s] Insufficient samples (%d). Skipping.", 
                            traj_name, length(samples)))
            next
          }
          
          message(sprintf("   ▶ [%s] Computing correlations (n=%d samples)...", 
                          traj_name, length(samples)))
          
          # 발현 매트릭스 (samples × genes)
          expr_traj <- t(expr[top_20_markers, samples])
          # 면역 매트릭스 (samples × cell types)
          cb_traj <- cb_mat[samples, ]
          
          # Spearman 상관 + p-value
          cor_mat <- matrix(NA, nrow=length(top_20_markers), ncol=ncol(cb_traj),
                            dimnames=list(top_20_markers, colnames(cb_traj)))
          p_mat <- cor_mat
          
          for(g in top_20_markers) {
            for(ct in colnames(cb_traj)) {
              r <- tryCatch(cor.test(expr_traj[, g], cb_traj[, ct], method="spearman"),
                            error = function(e) NULL)
              if(!is.null(r)) { 
                cor_mat[g, ct] <- r$estimate
                p_mat[g, ct] <- r$p.value 
              }
            }
          }
          
          # 유의성 별표
          sig_mat <- ifelse(p_mat < 0.001, "***",
                            ifelse(p_mat < 0.01, "**",
                                   ifelse(p_mat < 0.05, "*", "")))
          
          # Heatmap 생성 (PDF + JPG)
          plot_filename <- sprintf("Top20_x_22Cells_%s", traj_name)
          
          pdf(file.path(out_marker_panel, paste0(plot_filename, ".pdf")), 
              width = 14, height = 8)
          pheatmap(cor_mat,
                   color = colorRampPalette(c("#377EB8", "white", "#E41A1C"))(100),
                   breaks = seq(-1, 1, length.out=101),
                   cluster_rows = TRUE, cluster_cols = TRUE,
                   display_numbers = matrix(sprintf("%.2f%s", cor_mat, sig_mat), 
                                            nrow=nrow(cor_mat)),
                   number_color = "black", fontsize_number = 7,
                   fontsize_row = 9, fontsize_col = 8,
                   main = sprintf("BPWV-28 Top 20 Markers × CIBERSORT 22 Cells — %s\n(*p<0.05, **p<0.01, ***p<0.001)", 
                                  traj_name))
          dev.off()
          
          jpeg(file.path(out_marker_panel, paste0(plot_filename, ".jpg")),
               width = 14*300, height = 8*300, res = 300)
          pheatmap(cor_mat,
                   color = colorRampPalette(c("#377EB8", "white", "#E41A1C"))(100),
                   breaks = seq(-1, 1, length.out=101),
                   cluster_rows = TRUE, cluster_cols = TRUE,
                   display_numbers = matrix(sprintf("%.2f%s", cor_mat, sig_mat), 
                                            nrow=nrow(cor_mat)),
                   number_color = "black", fontsize_number = 7,
                   fontsize_row = 9, fontsize_col = 8,
                   main = sprintf("BPWV-28 Top 20 Markers × CIBERSORT 22 Cells — %s", 
                                  traj_name))
          dev.off()
          
          # 결과 저장용
          cor_results_all[[paste0(traj_name, "_Correlation")]] <- 
            as.data.frame(cor_mat) %>% rownames_to_column("Marker")
          cor_results_all[[paste0(traj_name, "_Pvalue")]] <- 
            as.data.frame(p_mat) %>% rownames_to_column("Marker")
          
          message(sprintf("       ✅ [%s] Heatmap saved.", traj_name))
        }
        
        # 6. 통합 엑셀 저장
        if(length(cor_results_all) > 0) {
          write_xlsx(cor_results_all, 
                     file.path(out_marker_panel, "00_Marker_Immune_Correlation_All.xlsx"))
          
          # 7. 핵심 마커 (Top 1 Winner 우선) 궤적 비교 차트 (3-way일 때만)
          if(is_3way && length(trajectories) >= 2) {
            focus_marker <- top_20_markers[1]
            
            df_focus <- bind_rows(lapply(names(trajectories), function(tn) {
              cor_sheet <- cor_results_all[[paste0(tn, "_Correlation")]]
              p_sheet <- cor_results_all[[paste0(tn, "_Pvalue")]]
              
              if(is.null(cor_sheet) || !focus_marker %in% cor_sheet$Marker) return(NULL)
              
              cor_row <- cor_sheet %>% filter(Marker == focus_marker)
              p_row <- p_sheet %>% filter(Marker == focus_marker)
              
              data.frame(
                CellType = setdiff(colnames(cor_row), "Marker"),
                Correlation = as.numeric(cor_row[1, -1]),
                P_value = as.numeric(p_row[1, -1]),
                Trajectory = tn
              )
            }))
            
            if(nrow(df_focus) > 0) {
              df_focus <- df_focus %>%
                mutate(Sig = ifelse(P_value < 0.05, "Significant", "ns"))
              
              p_focus <- ggplot(df_focus, 
                                aes(x = reorder(CellType, Correlation), 
                                    y = Correlation, fill = Trajectory)) +
                geom_bar(stat = "identity", position = position_dodge(0.8), 
                         color = "black", linewidth = 0.2) +
                geom_text(data = df_focus %>% filter(Sig == "Significant"),
                          aes(label = "*"), 
                          position = position_dodge(0.8), 
                          vjust = ifelse(df_focus %>% filter(Sig == "Significant") %>% pull(Correlation) > 0, -0.3, 1.3),
                          size = 5, fontface = "bold") +
                coord_flip() + 
                theme_bw(base_size = 10) +
                scale_fill_manual(values = c("NvP"="#377EB8", "NvR"="#4DAF4A", "PvR"="#E41A1C")) +
                labs(title = sprintf("%s — Immune Cell Correlation Across N/P/R Trajectories", 
                                     focus_marker),
                     subtitle = "* indicates p < 0.05",
                     x = "Immune Cell Type (CIBERSORT)", 
                     y = "Spearman Correlation Coefficient") +
                theme(legend.position = "bottom",
                      plot.title = element_text(face = "bold"))
              
              save_plot_combo(p_focus, 
                              file.path(out_marker_panel, 
                                        sprintf("%s_Trajectory_Comparison", focus_marker)),
                              w = 10, h = 9)
              
              message(sprintf("       ✅ %s trajectory comparison plot saved.", focus_marker))
            }
          }
        }
        
        # universal_immune_results에 저장 (Module 4.A.4 통합 summary 호환)
        universal_immune_results$marker_immune_correlation <- cor_results_all
        
        message("   ✅ Module 4.A.5 (Marker-Centric Panel) completed.")
      }
    }
    
  }, error = function(e) {
    message(sprintf("   ⚠️ Module 4.A.5 Error: %s", e$message))
  })
  
  ### ======================================================================================= ###
  ### [Module 4.A.6] Wang2025-style Cell-Cell Correlation + Integrated Network Panels         ###
  ### [기능] Panel B (Cell-Cell 22×22 상관) + Panel E (Marker-Cell 통합 network)              ###
  ### [의존] target_genes, deconv_results$cibersort, expr, meta_analysis                      ###
  ### ======================================================================================= ###
  
  message("\n### [Module 4.A.6] Wang2025-style Cell-Cell + Integrated Network ###")
  
  # 추가 라이브러리 (network용)
  if(!requireNamespace("igraph", quietly = TRUE)) install.packages("igraph")
  if(!requireNamespace("ggraph", quietly = TRUE)) install.packages("ggraph")
  if(!requireNamespace("tidygraph", quietly = TRUE)) install.packages("tidygraph")
  suppressMessages({
    library(igraph); library(ggraph); library(tidygraph)
  })
  
  tryCatch({
    # 1. CIBERSORT 데이터 (Module 4.A.5에서 이미 사용한 것 재활용)
    if(is.null(deconv_results$cibersort)) {
      cb_file <- file.path(dir_imm_v2, "0_CIBERSORT_Raw_Results.xlsx")
      if(file.exists(cb_file)) {
        cb_data <- read_excel(cb_file, sheet = "Cell_Fractions")
      } else {
        stop("CIBERSORT data not available.")
      }
    } else {
      cb_data <- deconv_results$cibersort
    }
    
    cb_mat_full <- cb_data %>% column_to_rownames("cell_type") %>% as.matrix() %>% t()
    
    # Top 20 마커
    master_file <- file.path(adv_dir, "3_ML_Tournament", "00_FINAL_META_MASTER_RANKING.xlsx")
    if(file.exists(master_file)) {
      top_20_markers <- read_excel(master_file) %>% head(20) %>% pull(Gene)
    } else {
      top_20_markers <- target_genes[1:min(20, length(target_genes))]
    }
    top_20_markers <- intersect(top_20_markers, rownames(expr))
    
    # 출력 폴더
    out_wang_panel <- file.path(dir_imm_v2, "Wang2025_Style_BE_Panels")
    dir.create(out_wang_panel, recursive = TRUE, showWarnings = FALSE)
    
    # 궤적 정의
    if(is_3way) {
      trajectories <- list(
        NvP = meta_analysis %>% filter(Group %in% c("Normal", "Primary")) %>% pull(Sample),
        NvR = meta_analysis %>% filter(Group %in% c("Normal", "Recurrence")) %>% pull(Sample),
        PvR = meta_analysis %>% filter(Group %in% c("Primary", "Recurrence")) %>% pull(Sample)
      )
    } else {
      trajectories <- list(Full = meta_analysis %>% pull(Sample))
    }
    
    for(traj_name in names(trajectories)) {
      samples <- intersect(trajectories[[traj_name]], 
                           intersect(colnames(expr), rownames(cb_mat_full)))
      
      if(length(samples) < 10) next
      
      cb_mat <- cb_mat_full[samples, ]
      .cb_sd <- apply(cb_mat, 2, stats::sd, na.rm = TRUE)   # [FIX-4A6-ZEROVAR 261017g] 분산 0 세포형 → 상관 NA → corrplot hclust 오류 (구: Bench LUAD 에서 모듈 전체 실패)
      if (any(!is.finite(.cb_sd) | .cb_sd == 0)) {
        message(sprintf("   [4.A.6] %s: 분산 0 세포형 %d개 제외 (%s)", traj_name, sum(!is.finite(.cb_sd) | .cb_sd == 0),
                        paste(colnames(cb_mat)[!is.finite(.cb_sd) | .cb_sd == 0], collapse = ", ")))
        cb_mat <- cb_mat[, is.finite(.cb_sd) & .cb_sd > 0, drop = FALSE]
      }
      expr_traj <- t(expr[top_20_markers, samples])
      
      # ===== Panel B: Cell-Cell 22×22 Pearson Correlation =====
      message(sprintf("   ▶ [%s] Panel B: Cell-Cell Correlation Matrix...", traj_name))
      
      cell_cor <- cor(cb_mat, method = "pearson", use = "pairwise.complete.obs")
      
      pdf(file.path(out_wang_panel, sprintf("Panel_B_CellCell_Correlation_%s.pdf", traj_name)),
          width = 12, height = 10)
      corrplot(cell_cor, method = "color", type = "full", order = "hclust",
               addCoef.col = "black", tl.col = "black", tl.srt = 45, 
               number.cex = 0.55, tl.cex = 0.7,
               col = colorRampPalette(c("#377EB8", "white", "#E41A1C"))(200),
               title = sprintf("Cell-Cell Correlation Matrix — %s", traj_name),
               mar = c(0, 0, 2, 0))
      dev.off()
      
      jpeg(file.path(out_wang_panel, sprintf("Panel_B_CellCell_Correlation_%s.jpg", traj_name)),
           width = 12*300, height = 10*300, res = 300)
      corrplot(cell_cor, method = "color", type = "full", order = "hclust",
               addCoef.col = "black", tl.col = "black", tl.srt = 45,
               number.cex = 0.55, tl.cex = 0.7,
               col = colorRampPalette(c("#377EB8", "white", "#E41A1C"))(200),
               title = sprintf("Cell-Cell Correlation Matrix — %s", traj_name),
               mar = c(0, 0, 2, 0))
      dev.off()
      
      # ===== Panel E: Integrated Marker-Cell Network =====
      message(sprintf("   ▶ [%s] Panel E: Integrated Network...", traj_name))
      
      # Marker-Cell 상관 (모든 20×22 조합)
      edges_marker_list <- list()
      for(g in top_20_markers) {
        for(ct in colnames(cb_mat)) {
          r <- tryCatch(cor.test(expr_traj[, g], cb_mat[, ct], method = "spearman"),
                        error = function(e) NULL)
          if(!is.null(r) && !is.na(r$p.value)) {
            edges_marker_list[[length(edges_marker_list) + 1]] <- data.frame(
              from = g, to = ct, r = r$estimate, p = r$p.value,
              edge_type = ifelse(r$p.value >= 0.05, "Not",
                                 ifelse(r$estimate > 0, "Positive", "Negative")),
              weight = abs(r$estimate)
            )
          }
        }
      }
      edges_marker <- bind_rows(edges_marker_list) %>%
        filter(p < 0.05 & abs(r) > 0.2)  # 유의하고 의미 있는 엣지만
      
      # Cell-Cell 강한 상관 (|r| > 0.3)
      cell_cor_long <- expand.grid(from = colnames(cb_mat), to = colnames(cb_mat),
                                   stringsAsFactors = FALSE) %>%
        mutate(r = as.vector(cell_cor)) %>%
        filter(from < to & abs(r) > 0.3) %>%
        mutate(edge_type = "Cell-Cell", weight = abs(r), p = NA)
      
      if(nrow(edges_marker) == 0) {
        message(sprintf("       !! [%s] No significant marker-cell edges. Skipping network.", traj_name))
        next
      }
      
      # Edge 통합
      edges_all <- bind_rows(
        edges_marker %>% dplyr::select(from, to, weight, edge_type),
        cell_cor_long %>% dplyr::select(from, to, weight, edge_type)
      )
      
      # Node 정의
      nodes <- data.frame(name = unique(c(edges_all$from, edges_all$to))) %>%
        mutate(type = ifelse(name %in% top_20_markers, "Marker", "Immune_Cell"))
      
      # tidygraph 객체 생성
      g_net <- tbl_graph(nodes = nodes, edges = edges_all, directed = FALSE)
      
      # Network 시각화
      set.seed(123)
      p_network <- ggraph(g_net, layout = "fr") +
        geom_edge_link(aes(color = edge_type, width = weight), alpha = 0.5) +
        geom_node_point(aes(color = type, size = type)) +
        geom_node_text(aes(label = name), repel = TRUE, size = 2.8, max.overlaps = Inf,
                       fontface = "bold") +
        scale_edge_color_manual(values = c("Positive" = "#E41A1C", 
                                           "Negative" = "#377EB8", 
                                           "Cell-Cell" = "grey60"),
                                name = "Edge Type") +
        scale_edge_width(range = c(0.3, 1.5), name = "abs(r)") +
        scale_color_manual(values = c("Marker" = "#FF7F00", "Immune_Cell" = "#984EA3"),
                           name = "Node Type") +
        scale_size_manual(values = c("Marker" = 5, "Immune_Cell" = 4),
                          name = "Node Type") +
        theme_void(base_size = 11) +
        labs(title = sprintf("Integrated Marker-Immune Cell Network — %s", traj_name),
             subtitle = sprintf("Top 20 markers + 22 cells | Marker-Cell: p<0.05 & |r|>0.2 | Cell-Cell: |r|>0.3")) +
        theme(legend.position = "right",
              plot.title = element_text(face = "bold", size = 13),
              plot.subtitle = element_text(size = 9))
      
      save_plot_combo(p_network,
                      file.path(out_wang_panel, sprintf("Panel_E_Network_%s", traj_name)),
                      w = 14, h = 11)
      
      # Edge 데이터 저장
      write_xlsx(list(
        Marker_Cell_Edges = edges_marker,
        CellCell_Strong = cell_cor_long,
        All_Edges = edges_all
      ), file.path(out_wang_panel, sprintf("Panel_E_Network_Edges_%s.xlsx", traj_name)))
      
      message(sprintf("       ✅ [%s] Panel B & E saved.", traj_name))
    }
    
    message("   ✅ Module 4.A.6 (Wang 2025-style B+E panels) completed.")
    
  }, error = function(e) {
    message(sprintf("   ⚠️ Module 4.A.6 Error: %s", e$message))
  })
  
  ### ======================================================================================= ###
  ### [Module 4.A.4] Integrated Summary & Excel Export                                        ###
  ### ======================================================================================= ###
  
  message("\n### [Module 4.A.4] Integrated Summary ###")
  
  tryCatch({
    summary_sheets <- list()
    
    if(length(deconv_results) > 0) {
      for(eng in names(deconv_results)) {
        if(is.null(deconv_results[[eng]])) next
        
        df_eng <- deconv_results[[eng]] %>%
          pivot_longer(cols = -cell_type, names_to = "Sample", values_to = "Score") %>%
          left_join(meta_analysis %>% dplyr::select(Sample, Group), by = "Sample") %>%
          filter(!is.na(Group)) %>%
          group_by(cell_type, Group) %>%
          summarise(Mean = mean(Score, na.rm = TRUE),
                    SD = sd(Score, na.rm = TRUE),
                    N = n(), .groups = "drop") %>%
          pivot_wider(names_from = Group, 
                      values_from = c(Mean, SD, N),
                      names_glue = "{Group}_{.value}")
        
        summary_sheets[[paste0(toupper(eng), "_Summary")]] <- df_eng
      }
    }
    
    if(!is.null(universal_immune_results$tls)) {
      summary_sheets[["TLS_Scores"]] <- universal_immune_results$tls %>%
        dplyr::select(Sample, Group, contains("TLS"), contains("zone"), contains("Cntr"), contains("Endothel"))
    }
    
    if(!is.null(universal_immune_results$crosstalk)) {
      cor_export <- as.data.frame(universal_immune_results$crosstalk$correlation) %>%
        rownames_to_column("Marker")
      summary_sheets[["Crosstalk_Correlation"]] <- cor_export
      
      if(!is.null(universal_immune_results$crosstalk$lr_pairs) && 
         nrow(universal_immune_results$crosstalk$lr_pairs) > 0) {
        summary_sheets[["LR_Pairs"]] <- universal_immune_results$crosstalk$lr_pairs
      }
    }
    
    methods_info <- data.frame(
      Component = c("Analysis Mode", 
                    "Comparison Groups",
                    "Deconvolution Engines",
                    "TLS Signatures",
                    "Crosstalk Targets",
                    "TLS Survival Reference",
                    "Cohort Sizes"),
      Detail = c(analysis_mode,
                 paste(group_levels_detected, collapse = " vs "),
                 paste(names(deconv_results)[!sapply(deconv_results, is.null)], collapse = " + "),
                 "Cabrita 2020 (12-chemokine) + Hallmark (B/T zones, FDC, GC, HEV)",
                 "Top 6 ML winners",
                 TLS_SURVIVAL_TARGET,
                 paste(sapply(group_factor_levels, function(g) 
                   sprintf("%s = %d", g, sum(meta_analysis$Group == g, na.rm = TRUE))), 
                   collapse = "; "))
    )
    summary_sheets[["Methods_Info"]] <- methods_info
    
    if(length(summary_sheets) > 0) {
      out_file <- file.path(dir_imm_v2, "00_INTEGRATED_IMMUNE_SUMMARY.xlsx")
      write_xlsx(summary_sheets, out_file)
      message(sprintf("   ✅ Integrated summary: %s", out_file))
      message(sprintf("       Sheets: %d", length(summary_sheets)))
    }
    
    # 콘솔 보고서
    message("\n========================================================")
    message("   📊 IMMUNE ANALYSIS COMPLETE — Summary")
    message("========================================================")
    message(sprintf("   Mode: %s", analysis_mode))
    active_engines <- names(deconv_results)[!sapply(deconv_results, is.null)]
    message(sprintf("   Engines completed: %d", length(active_engines)))
    for(eng in active_engines) {
      message(sprintf("      ✅ %s", toupper(eng)))
    }
    message(sprintf("   TLS Analysis: %s", ifelse(RUN_TLS_ANALYSIS, "✅", "skipped")))
    message(sprintf("   Crosstalk Analysis: %s", ifelse(RUN_CROSSTALK, "✅", "skipped")))
    message(sprintf("   Output: %s", dir_imm_v2))
    message("========================================================\n")
    
  }, error = function(e) {
    message(sprintf("   ⚠️ Summary Error: %s", e$message))
  })
  
  message("✅ Module 4.A.4 (Integrated Summary) completed.")
  message("\n🎉 Universal Immune Analysis Suite — All Modules Done.\n")
  
  
  
  
  
  # =======================================================================================
  # [Module 5] Clinical Nomogram & Calibration (Independent Validation 버전)
  # =======================================================================================
  message("\n### [Module 5] Clinical Nomogram & Validation ###")
  
  try({
    # 1. 훈련셋(TRAIN) 기반 Nomogram 모델 피팅
    train_data_full <- risk_list$TRAIN 
    
    # [교정] rms 패키지의 datadist 함수가 무관한 임상 열(결측이 높은 RFS/DES)을 요약하다 오류를 내지 않도록 필수 컬럼만 정제 [1]
    nomo_cols <- intersect(c("OS_Time", "OS_Status", "Age", "Risk_Score"), colnames(train_data_full))
    train_data_nomo <- na.omit(train_data_full[, nomo_cols, drop=FALSE])
    
    dd <- datadist(train_data_nomo); options(datadist="dd")
    
    # Cox 모델 학습
    f_nomo <- cph(Surv(OS_Time, OS_Status) ~ Age + Risk_Score, 
                  data = train_data_nomo, x=TRUE, y=TRUE, surv=TRUE)
    
    # 2. Nomogram 시각화
    surv_func <- Survival(f_nomo)
    save_base_plot(function() {
      plot(nomogram(f_nomo, fun=list(function(x) surv_func(365, x), 
                                     function(x) surv_func(730, x)), 
                    funlabel=c("1-Y Survival", "2-Y Survival")))
    }, file.path(dir_nomo, "Clinical_Nomogram"), w=12, h=8)
    
    # 3. Calibration 검증 (External 셋에만 적용)
    for(s in c("EXTERNAL")) {
      if(!is.null(risk_list[[s]])) {
        dat <- risk_list[[s]]
        # 훈련된 f_nomo를 사용하여 calibration 확인
        set.seed(123)   # [SEED] 결과 재현성 — 이 단계는 시드가 없어 앞단 코드가 바뀌면 값이 흔들렸다
        cal <- calibrate(f_nomo, method="boot", B=100, u=365, data=dat)
        save_base_plot(function() plot(cal, main=paste("Calibration 1-Y:", s)), 
                       file.path(dir_nomo, paste0("Calibration_", s)), w=6, h=6)
      }
    }
  })
  
  
  ### ======================================================================================= ###
  ### [Module 6] Triple Mendelian Randomization (Full Pipeline - v51.0 API Fixed)
  ### ======================================================================================= ###
  message("\n### [Module 6] Triple MR Analysis ###")
  
  # 1. API 주소 및 토큰 설정 (OpenGWAS 토큰 발급 필수)
  # https://gwas.mrcieu.ac.uk/ 에서 구글 로그인 후 Profile 페이지에서 토큰 발급 가능
  options(ieugwasr_api = "https://api.opengwas.io/api/")
  
  # 토큰이 있다면 아래 주석을 풀고 입력하세요. (없으면 일부 eQTL 조회가 막힐 수 있습니다)
  # [MR-OFF] 하드코딩 토큰 삭제 (2026-06-07 만료 · 계정 정보 포함). 재개 시 .Renviron 의 OPENGWAS_JWT 사용
  
  outcome_id <- "finn-b-C3_GBM_EXALLC" 
  
  run_mr_pipeline_v51 <- function(target_genes, group_label) {
    mr_combined <- data.frame()
    
    for(gene in head(target_genes, 30)) { # API 보호를 위해 최대 30개 제한
      message(paste("   ... Fetching MR data for:", gene))
      
      tryCatch({
        # 1. ENSEMBL ID 매핑
        ens_id <- mapIds(org.Hs.eg.db, keys=gene, column="ENSEMBL", keytype="SYMBOL", multiVals="first")
        if(is.na(ens_id) || is.null(ens_id)) stop("ENSEMBL ID Mapping Failed")
        
        # 2. Exposure 데이터 추출 (p-value를 5e-5로 살짝 완화하여 SNP 확보 확률을 높임)
        exp_dat <- extract_instruments(paste0("eqtl-a-", ens_id), p1 = 5e-5)
        if(is.null(exp_dat) || nrow(exp_dat) == 0) stop("No eQTL SNPs found in OpenGWAS")
        
        # 3. Outcome 데이터 추출 및 조화(Harmonise)
        out_dat <- extract_outcome_data(snps = exp_dat$SNP, outcomes = outcome_id)
        if(is.null(out_dat) || nrow(out_dat) == 0) stop("No matching SNPs in Outcome dataset")
        
        dat_harm <- harmonise_data(exposure_dat = exp_dat, outcome_dat = out_dat)
        
        # 4. MR 실행
        res <- mr(dat_harm)
        if(nrow(res) > 0) {
          res$Gene <- gene
          res$Group <- group_label
          mr_combined <- bind_rows(mr_combined, res)
          message("       -> ✅ MR Success")
        }
        
      }, error = function(e) {
        # 에러가 발생하면 왜 발생했는지 출력 (빈 폴더 원인 규명)
        message(paste("       -> ❌ Skipped:", e$message))
      })
    }
    
    # 결과 저장
    if(nrow(mr_combined) > 0) {
      write_xlsx(mr_combined, file.path(dir_mr, paste0("MR_Results_", group_label, ".xlsx")))
      message(paste("   -> ✅ MR Results saved for", group_label))
    } else {
      message("   -> ⚠️ No significant MR results could be extracted for any genes.")
    }
  }
  
  # 실행
  if (isTRUE(RUN_MR)) {   # [MR-OFF]
    run_mr_pipeline_v51(target_genes, "1_Clean_Champions")
  } else {
    message("   -> [Module 6] MR 미실행 (RUN_MR = FALSE: OpenGWAS 인증 불가). 결과 해석에 사용하지 않음")
    writeLines("MR not performed: OpenGWAS API authentication unavailable (RUN_MR = FALSE).",
               file.path(dir_mr, "MR_NOT_PERFORMED.txt"))
  }
  
  
  ### ======================================================================================= ###
  ### [Module 4.8] THE DIAGNOSTIC TRANSITION BRIDGE (Grid Visuals - v36.2 복구)               ###
  ### ======================================================================================= ###
  message("\n━━━ 🌉 Generating Diagnostic Transition Bridge Series ━━━")
  
  theme_bridge <- function() { theme_minimal(base_size = 10) + theme(legend.position = "none", axis.text.x = element_text(face = "bold"), plot.title = element_text(face = "bold", size = 12, hjust = 0.5)) }
  
  # A. ML Winner Transition (Clean 20 Genes)
  plot_list_ml <- list()
  for(gene in target_genes[1:min(20, length(target_genes))]) {
    df_ml <- data.frame(Sample = colnames(expr), Expr = as.numeric(expr[gene, ])) %>% left_join(meta %>% dplyr::select(Sample, Group), by = "Sample") %>% filter(Group %in% c("Normal", "Recurrence"))
    plot_list_ml[[gene]] <- ggplot(df_ml, aes(x = factor(Group, levels=c("Normal","Recurrence")), y = Expr, fill = Group)) + geom_violin(alpha = 0.3) + geom_line(aes(group = 1), stat = "summary", fun = mean, color = "black", alpha = 0.4) + geom_point(stat = "summary", fun = mean, aes(color = Group), size = 2.5) + scale_fill_manual(values = c("Normal" = "#4DAF4A", "Recurrence" = "#377EB8")) + labs(title = gene, x = "", y = "") + theme_bridge()
  }
  grand_ml_grid <- gridExtra::arrangeGrob(grobs = plot_list_ml, ncol = 5, top = textGrob("\nTop 20 Clean Diagnostic Markers: N -> R Transition\n", gp = gpar(fontsize = 18, fontface = "bold")))
  ggsave(file.path(bridge_dir, "Transition_1_ML_Winners.jpg"), grand_ml_grid, width = 15, height = 12, dpi = 300)
  
  # B. Functional Pathway Transition (v36.2 복구)
  message(" -> [B] Drawing Functional Pathway Transition...")
  # 발암 및 증식 관련 경로 선정: Cell Cycle, DNA Replication, p53, PI3K-Akt, Glioma
  target_pw_ids <- c("hsa04110", "hsa03030", "hsa04115", "hsa04151", "hsa05214")
  pw_names <- c("Cell Cycle (Proliferation)", "DNA Replication", "p53 (Apoptosis Control)", "PI3K-Akt (Survival)", "Glioma Initiation")
  names(pw_names) <- target_pw_ids
  
  try({
    kegg_to_symbol <- clusterProfiler::download_KEGG("hsa")
    pw_genesets <- list()
    for(pw_id in target_pw_ids) {
      entrez_ids <- kegg_to_symbol$KEGGPATHID2EXTID %>% filter(from == pw_id) %>% pull(to)
      symbols <- bitr(entrez_ids, fromType="ENTREZID", toType="SYMBOL", OrgDb=org.Hs.eg.db)$SYMBOL
      pw_genesets[[pw_id]] <- intersect(symbols, rownames(expr))
    }
    
    # GSVA 최신버전 대응
    if (packageVersion("GSVA") >= "1.50.0") {
      param_pw <- ssgseaParam(as.matrix(expr), pw_genesets)
      pw_ssgsea <- gsva(param_pw)
    } else {
      pw_ssgsea <- gsva(as.matrix(expr), pw_genesets, method = "ssgsea", kcdf = "Gaussian")
    }
    
    df_pw_trans <- as.data.frame(t(pw_ssgsea)) %>% rownames_to_column("Sample") %>%
      left_join(meta %>% dplyr::select(Sample, Group), by = "Sample") %>%
      filter(Group %in% c("Normal", "Recurrence")) %>%
      mutate(Group = factor(Group, levels = c("Normal", "Recurrence")))
    
    plot_list_pw <- list()
    for(pid in target_pw_ids) {
      plot_list_pw[[pid]] <- ggplot(df_pw_trans, aes(x = Group, y = .data[[pid]], fill = Group)) +
        geom_violin(alpha = 0.3, color = NA) +
        geom_line(aes(group = 1), stat = "summary", fun = mean, color = "black", linewidth = 1) +
        geom_point(stat = "summary", fun = mean, aes(color = Group), size = 3.5) +
        scale_fill_manual(values = c("Normal" = "#4DAF4A", "Recurrence" = "#377EB8")) +
        labs(title = pw_names[pid], x = "", y = "Pathway Activity") + theme_bridge()
    }
    grand_pw_grid <- gridExtra::arrangeGrob(grobs = plot_list_pw, ncol = 3,
                                            top = grid::textGrob("\nFunctional Switch: Normal Brain vs Recurrent GBM\n", 
                                                                 gp = grid::gpar(fontsize = 18, fontface = "bold")))
    ggsave(file.path(bridge_dir, "Transition_2_Pathway_Dynamics.jpg"), grand_pw_grid, width = 15, height = 10, dpi = 300)
  }, silent = TRUE)
  
  
  ### ======================================================================================= ###
  ### [FIXED] Module 4.9: Diagnostic Initiation Index (DII/SSI - v36.2 복구)                 ###
  ### ======================================================================================= ###
  message("\n━━━ [4.9] Calculating Diagnostic Initiation Index (DII) ━━━")
  
  # 1. 대상 유전자 및 가중치 설정 (최대 20개)
  scoring_genes <- intersect(target_genes[1:min(20, length(target_genes))], rownames(expr))
  gene_weights <- ifelse(deg_res$logFC[match(scoring_genes, deg_res$Gene)] > 0, 1, -1)
  
  # 2. 데이터 추출 및 스케일링
  # 샘플을 행으로, 유전자를 열로 변환 (1336 samples x 20 genes)
  expr_sub <- t(expr[scoring_genes, ]) 
  scaled_mat <- scale(expr_sub)
  
  # 3. 샘플별 점수 계산 (행렬 곱셈 사용: 1336x20 %*% 20x1 = 1336x1)
  # rowSums(scaled_mat * gene_weights)와 동일하지만 행렬 곱이 더 빠르고 정확합니다.
  raw_scores <- as.numeric(scaled_mat %*% gene_weights)
  names(raw_scores) <- rownames(scaled_mat)
  
  # 4. 0-100 정규화 (Min-Max Scaling)
  dii_min <- min(raw_scores, na.rm=TRUE)
  dii_max <- max(raw_scores, na.rm=TRUE)
  diagnostic_index <- (raw_scores - dii_min) / (dii_max - dii_min) * 100
  
  # 5. meta 데이터에 안전하게 매핑 (샘플 ID 기준)
  meta$Diagnostic_Index <- diagnostic_index[match(meta$Sample, names(diagnostic_index))]
  
  # 6. 시각화 (정상 vs 프라이머리 비교)
  p_dii <- ggplot(meta %>% filter(Group %in% c("Normal", "Recurrence")), 
                  aes(x = factor(Group, levels=c("Normal","Recurrence")), y = Diagnostic_Index, fill = Group)) + 
    geom_boxplot(alpha = 0.7, outlier.shape = NA) + 
    geom_jitter(width = 0.2, alpha = 0.3, size = 1) + 
    scale_fill_manual(values = c("Normal" = "#4DAF4A", "Recurrence" = "#377EB8")) + 
    stat_compare_means(method = "t.test", label = "p.signif") + 
    labs(title = "GBM Diagnostic Initiation Index (DII)", 
         subtitle = paste0("Based on Top ", length(scoring_genes), " Clean Biomarkers"),
         x = "Condition", y = "Diagnostic Score (0-100)") + 
    theme_pubr()
  
  ggsave(file.path(bridge_dir, "Transition_4_Diagnostic_Index.jpg"), p_dii, width = 8, height = 7, dpi = 300)
  
  # 최종 결과 엑셀 저장
  write_xlsx(meta, file.path(adv_dir, "Final_Patient_Diagnostic_Scores.xlsx"))
  
  message(" ✅ [Module 4.9] Diagnostic Index 계산 및 시각화 완료.")
  
  ### ======================================================================================= ###
  ### Script 4.9.4: Deep Dive Split Analysis - v33.2 (Force Plotting All Genes)               ###
  ### [기능] 유의성(P<0.05) 여부와 상관없이 모든 타겟 유전자의 KM Plot을 생성하고 저장함      ###
  ### ======================================================================================= ###
  
  # --- 0. 라이브러리 로드 ---
  message("--- [Script 4.9.4] Loading Libraries ---")
  suppressMessages({
    library(tidyverse); library(data.table); library(writexl); library(readxl)
    library(survival); library(survminer); library(rms)
    library(ggplot2); library(ggrepel); library(viridis); library(pheatmap)
    library(clusterProfiler); library(org.Hs.eg.db); library(ReactomePA); library(DOSE); library(enrichplot)
  })
  
  # --- 1. 설정 및 데이터 로드 ---
  # [FIX-PATH] P-12 가 data_dir 에 암종 폴더를 추가했으므로 root_dir 도 맞춘다. 
  #   Part 1 저장 경로: main_output_dir / COHORT_PLAN$cancer / 0_Base_Data 
  root_dir <- "D:/Combined_Analysis_Results_v26_Normal-Recurrence DEG-ML(NR개량r)"    
  
  if(!dir.exists(root_dir)) stop("Root Not Found")
  
  data_dir <- file.path(root_dir, "0_Base_Data")
  track_name <- if(exists("curr_set")) paste0("01_DEG_POOL_", curr_set) else "01_DEG_POOL"
  
  current_path <- file.path(root_dir, paste0("Result_", track_name))
  
  # 저장 메인 폴더
  dive_root <- file.path(current_path, "13_Ultimate_Advanced_Analysis", "2_Deep_Dive_Analysis")
  dir.create(dive_root, recursive = TRUE, showWarnings = FALSE)
  
  # 데이터 로드
  message("-> Loading Data...")
  expr <- if(exists("curr_set")) readRDS(file.path(data_dir, paste0("Combined_Expr_", curr_set, ".rds"))) else readRDS(file.path(data_dir, "Combined_Expr_TRAIN.rds"))
  meta <- if(exists("curr_set")) readRDS(file.path(data_dir, paste0("Combined_Meta_", curr_set, ".rds"))) else readRDS(file.path(data_dir, "Combined_Meta_TRAIN.rds"))
  
  # ID 매칭 보정 (강제 패키지 명시)
  if(!"Sample" %in% colnames(meta)) {
    if("Sample_ID" %in% colnames(meta)) {
      meta <- meta %>% dplyr::rename(Sample = Sample_ID)
    } else {
      meta <- meta %>% tibble::rownames_to_column("Sample")
    }
  }
  meta$Sample <- gsub("\\.", "-", meta$Sample)
  colnames(expr) <- gsub("\\.", "-", colnames(expr))
  
  expr[!is.finite(expr)] <- 0
  expr[is.na(expr)] <- 0
  if(min(expr) < 0) expr <- expr - min(expr)
  
  # --- 2. 유전자 그룹 정의 ---
  message("--- 2. Defining 3 Gene Tracks ---")
  
  ml_file <- file.path(current_path, "7_ML_Feature_Selection", "Hub_Genes_Intersection_3Way.txt")
  list_selected <- if(file.exists(ml_file)) readLines(ml_file) else c()
  list_selected <- c()
  
  # 1순위: Script 8 Clean Biomarkers
  clean_file <- file.path(current_path, "13_Ultimate_Advanced_Analysis", 
                          "3_ML_Tournament", "Final_Consensus_Biomarkers_Flagged.xlsx")
  if(file.exists(clean_file)) {
    # 🚨 "01_Clean_Biomarkers" -> "Clean_Biomarkers" 로 시트명 수정 완료
    list_selected <- readxl::read_excel(clean_file, sheet = "Clean_Biomarkers") %>% pull(Gene)
    message(sprintf("   -> Using Script 8 Clean Biomarkers: %d genes", length(list_selected)))
  } else {
    # 2순위: BPWV-28 Master Ranking Top 20
    master_file <- file.path(current_path, "13_Ultimate_Advanced_Analysis", 
                             "3_ML_Tournament", "00_FINAL_META_MASTER_RANKING.xlsx")
    if(file.exists(master_file)) {
      list_selected <- readxl::read_excel(master_file) %>% head(20) %>% pull(Gene)
      message(sprintf("   -> Using 2nd-tier Top 20: %d genes", length(list_selected)))
    } else {
      stop("!! No ML result file found. Run Script 5 or 8 first.")
    }
  }
  
  list_selected <- intersect(list_selected, rownames(expr))
  list_selected <- intersect(list_selected, rownames(expr))
  
  deg_file <- file.path(current_path, "1_DEG_Volcano", "DEG_Results.tsv")
  list_up <- c(); list_down <- c()
  
  if(file.exists(deg_file)) {
    deg_res <- fread(deg_file)
    list_up <- deg_res %>% filter(Significance=="Upregulated") %>% arrange(adj.P.Val) %>% head(20) %>% pull(Gene)
    list_down <- deg_res %>% filter(Significance=="Downregulated") %>% arrange(adj.P.Val) %>% head(20) %>% pull(Gene)
  }
  list_up <- intersect(list_up, rownames(expr))
  list_down <- intersect(list_down, rownames(expr))
  
  all_targets <- unique(c(list_selected, list_up, list_down))
  writeLines(all_targets, file.path(dive_root, "Deep_Dive_All_Targets_Combined.txt"))
  
  analysis_lists <- list(
    "A_Selected_ML" = list_selected,
    "B_Top20_Up"    = list_up,
    "C_Top20_Down"  = list_down
  )
  
  # --- 3. 통합 분석 함수 (Force Plotting 적용) ---
  run_deep_dive <- function(genes, group_name, output_root) {
    
    if(length(genes) == 0) return(NULL)
    message(paste0("\n>>> Analyzing Group: ", group_name, " (", length(genes), " genes)"))
    
    # 그룹별 메인 폴더
    group_dir <- file.path(output_root, group_name)
    dir.create(group_dir, showWarnings = FALSE)
    
    # --- [Part 1] Enrichment ---
    dir_enr <- file.path(group_dir, "1_Enrichment")
    dir_enr_plot <- file.path(dir_enr, "_Plots")
    dir.create(dir_enr_plot, recursive = TRUE, showWarnings = FALSE)
    
    message("    ... Running Enrichment...")
    gene_df <- bitr(genes, fromType="SYMBOL", toType="ENTREZID", OrgDb=org.Hs.eg.db)
    entrez_ids <- gene_df$ENTREZID
    
    if(length(entrez_ids) > 0) {
      # GO BP
      try({
        ego <- enrichGO(entrez_ids, OrgDb=org.Hs.eg.db, ont="BP", pvalueCutoff=0.05, readable=TRUE)
        if(!is.null(ego) && nrow(ego)>0) {
          write_xlsx(as.data.frame(ego), file.path(dir_enr, "GO_BP.xlsx"))
          ggsave(file.path(dir_enr_plot, "Plot_GO_Dot.pdf"), dotplot(ego, showCategory=15), w=8, h=6)
          try({ ggsave(file.path(dir_enr_plot, "Plot_GO_Net.pdf"), cnetplot(ego, showCategory=5), w=10, h=8) }, silent=T)
        }
      }, silent=TRUE)
      
      # KEGG
      try({
        ekegg <- enrichKEGG(entrez_ids, organism='hsa', pvalueCutoff=0.05)
        if(!is.null(ekegg) && nrow(ekegg)>0) {
          ekegg <- setReadable(ekegg, OrgDb=org.Hs.eg.db, keyType="ENTREZID")
          write_xlsx(as.data.frame(ekegg), file.path(dir_enr, "KEGG.xlsx"))
          ggsave(file.path(dir_enr_plot, "Plot_KEGG_Dot.pdf"), dotplot(ekegg), w=8, h=6)
        }
      }, silent=TRUE)
      
      # DO
      try({
        edo <- enrichDO(entrez_ids, pvalueCutoff=0.05, readable=TRUE)
        if(!is.null(edo) && nrow(edo)>0) {
          write_xlsx(as.data.frame(edo), file.path(dir_enr, "Disease_Ontology.xlsx"))
          ggsave(file.path(dir_enr_plot, "Plot_DO_Dot.pdf"), dotplot(edo), w=8, h=6)
        }
      }, silent=TRUE)
    }
    
    # --- [Part 2] Survival (FIXED: Plot All) ---
    dir_surv <- file.path(group_dir, "2_Survival")
    dir_surv_plot <- file.path(dir_surv, "_Plots_KM")
    dir.create(dir_surv_plot, recursive = TRUE, showWarnings = FALSE)
    
    message("    ... Running Survival (Plotting ALL targets)...")
    pri_surv <- meta %>% filter(Group=="Recurrence", !is.na(OS_Time), OS_Time > 0, !is.na(OS_Status))
    pri_surv$OS_Time <- as.numeric(as.character(pri_surv$OS_Time))
    pri_surv$OS_Status <- as.numeric(as.character(pri_surv$OS_Status))
    
    cox_res <- data.frame()
    
    for(g in genes) {
      tryCatch({
        sdf <- pri_surv %>% mutate(Expr = as.numeric(expr[g, Sample]))
        
        # Cox Analysis
        fit_cox <- coxph(Surv(OS_Time, OS_Status) ~ Expr, data=sdf)
        s <- summary(fit_cox)
        p_val <- s$coefficients[5]
        hr_val <- s$conf.int[1]
        
        cox_res <- rbind(cox_res, data.frame(Gene=g, HR=hr_val, P=p_val))
        
        #  [FIX] 조건문 삭제: 무조건 그리기
        # P-value에 따라 파일명 태그 설정
        tag <- ifelse(p_val < 0.05, "Sig", "NonSig")
        
        cut_val <- median(sdf$Expr, na.rm=T)
        sdf$Strata <- ifelse(sdf$Expr > cut_val, "High", "Low")
        
        fit_km <- survfit(Surv(OS_Time, OS_Status) ~ Strata, data=sdf)
        
        p_km <- ggsurvplot(fit_km, data=sdf, pval=TRUE, 
                           title=paste0(g, " (P=", signif(p_val, 3), ")"), 
                           palette=c("red","blue"), ggtheme=theme_bw())
        
        # 파일명: [Sig/NonSig]_KM_[Gene].pdf
        pdf(file.path(dir_surv_plot, paste0(tag, "_KM_", g, ".pdf")), w=5, h=6)
        print(p_km)
        dev.off()
        
      }, error=function(e) message(paste("    !! Error plotting:", g)))
    }
    
    if(nrow(cox_res) > 0) {
      write_xlsx(cox_res %>% arrange(P), file.path(dir_surv, "Cox_Summary.xlsx"))
      
      top_cox <- head(cox_res %>% arrange(P), 20)
      p_for <- ggplot(top_cox, aes(x=HR, y=reorder(Gene, HR), color=P<0.05)) +
        geom_point(size=3) + geom_vline(xintercept=1, linetype="dashed") +
        scale_color_manual(values=c("FALSE"="grey", "TRUE"="red"), labels=c("P>=0.05", "P<0.05")) +
        theme_bw() + labs(title=paste("Prognostic Power:", group_name), x="Hazard Ratio", color="Significant")
      
      ggsave(file.path(dir_surv, "Forest_Plot_Summary.pdf"), p_for, w=6, h=8)
    }
    
    # --- [Part 3] WGCNA Integration ---
    dir_wgcna <- file.path(group_dir, "3_WGCNA")
    dir_wgcna_plot <- file.path(dir_wgcna, "_Plots")
    dir.create(dir_wgcna_plot, recursive = TRUE, showWarnings = FALSE)
    
    message("    ... Running WGCNA Integration...")
    wgcna_file <- file.path(current_path, "4_WGCNA_Network", "WGCNA_Full_Results.xlsx")
    
    if(file.exists(wgcna_file)) {
      wgcna_dat <- read_excel(wgcna_file)
      target_wgcna <- wgcna_dat %>% filter(Gene %in% genes)
      
      if(nrow(target_wgcna) > 0) {
        write_xlsx(target_wgcna, file.path(dir_wgcna, "Module_Mapping.xlsx"))
        
        p_mod <- ggplot(target_wgcna, aes(x=ModuleColor, fill=ModuleColor)) +
          geom_bar(color="black") + scale_fill_identity() + theme_bw() +
          labs(title=paste("Module Dist:", group_name), x="Module", y="Gene Count")
        ggsave(file.path(dir_wgcna_plot, "Plot_Module_Dist.pdf"), p_mod, w=6, h=5)
        
        gs_col <- grep("GS\\.", colnames(target_wgcna), value=T)[1]
        if(!is.na(gs_col)) {
          target_wgcna$GS_Val <- abs(as.numeric(target_wgcna[[gs_col]]))
          target_wgcna$MM_Val <- mapply(function(g,c) {
            col <- paste0("MM", c); if(col %in% names(target_wgcna)) as.numeric(target_wgcna[target_wgcna$Gene==g, col]) else NA
          }, target_wgcna$Gene, target_wgcna$ModuleColor)
          
          p_hub <- ggplot(target_wgcna, aes(x=MM_Val, y=GS_Val, color=ModuleColor)) +
            geom_point(size=3, alpha=0.8) + geom_text_repel(aes(label=Gene), max.overlaps=10) +
            scale_color_identity() + theme_bw() + 
            labs(title=paste("Hub Analysis:", group_name), x="Module Membership", y="Gene Significance")
          ggsave(file.path(dir_wgcna_plot, "Plot_Hub_Scatter.pdf"), p_hub, w=7, h=6)
        }
      }
    }
  }
  
  # --- 4. 실행 ---
  for(grp_name in names(analysis_lists)) {
    run_deep_dive(analysis_lists[[grp_name]], grp_name, dive_root)
  }
  
  
  message("\n✅ [Script 4.9.4] Deep Dive Completed: All Plots Saved (Sig & NonSig).")
  
  
  
  ### ======================================================================================= ###
  ### Script 4.9.6: WGCNA Module-Centric Deep Dive Analysis - v32.5 (Plot Separated)          ###
  ### ======================================================================================= ###
  
  # --- 0. 라이브러리 로드 ---
  message("--- [Script 4.9.6] Loading Libraries ---")
  suppressMessages({
    library(tidyverse); library(data.table); library(writexl); library(readxl)
    library(survival); library(survminer); library(rms)
    library(ggplot2); library(ggrepel); library(viridis); library(pheatmap)
    library(clusterProfiler); library(org.Hs.eg.db); library(ReactomePA); library(enrichplot)
  })
  
  # --- 1. 설정 및 데이터 로드 ---
  # [FIX-PATH] P-12 가 data_dir 에 암종 폴더를 추가했으므로 root_dir 도 맞춘다. #   Part 1 저장 경로: main_output_dir / COHORT_PLAN$cancer / 0_Base_Data
  root_dir <- "D:/Combined_Analysis_Results_v26_Normal-Recurrence DEG-ML(NR개량r)"
  if(!dir.exists(root_dir)) stop("!!! Root Directory not found.")
  
  
  
  
  data_dir <- file.path(root_dir, "0_Base_Data")
  track_name <- if(exists("curr_set")) paste0("01_DEG_POOL_", curr_set) else "01_DEG_POOL"
  
  current_path <- file.path(root_dir, paste0("Result_", track_name))
  
  module_root <- file.path(current_path, "13_Ultimate_Advanced_Analysis", "6_WGCNA_Module_Deep_Dive")
  dir.create(module_root, recursive = TRUE, showWarnings = FALSE)
  
  meta <- if(exists("curr_set")) readRDS(file.path(data_dir, paste0("Combined_Meta_", curr_set, ".rds"))) else readRDS(file.path(data_dir, "Combined_Meta_TRAIN.rds")) # 수정됨
  expr <- if(exists("curr_set")) readRDS(file.path(data_dir, paste0("Combined_Expr_", curr_set, ".rds"))) else readRDS(file.path(data_dir, "Combined_Expr_TRAIN.rds")) # 수정
  
  # ✅ 수정 후
  if(!"Sample" %in% colnames(meta)) {
    if("Sample_ID" %in% colnames(meta)) {
      meta <- meta %>% dplyr::rename(Sample = "Sample_ID")  # 따옴표 추가
    } else {
      meta <- meta %>% tibble::rownames_to_column("Sample")
    }
  }
  meta$Sample <- gsub("\\.", "-", meta$Sample)
  colnames(expr) <- gsub("\\.", "-", colnames(expr))
  
  meta$OS_Time <- as.numeric(as.character(meta$OS_Time))
  meta$OS_Status <- as.numeric(as.character(meta$OS_Status))
  
  expr[!is.finite(expr)] <- 0
  expr[is.na(expr)] <- 0
  if(min(expr) < 0) expr <- expr - min(expr)
  
  # --- 2. 입력 데이터 준비 ---
  wgcna_file <- file.path(current_path, "4_WGCNA_Network", "WGCNA_Full_Results.xlsx")
  if(!file.exists(wgcna_file)) stop("!!! WGCNA Results not found.")
  wgcna_dat <- read_excel(wgcna_file)
  
  target_file <- file.path(current_path, "13_Ultimate_Advanced_Analysis", "2_Deep_Dive_Analysis", "Deep_Dive_All_Targets_Combined.txt")
  if(file.exists(target_file)) {
    targets <- readLines(target_file)
    message(paste("  -> Loaded Targets:", length(targets)))
  } else {
    stop("!!! Deep Dive Targets not found.")
  }
  
  # --- 3. 핵심 모듈 선정 ---
  target_in_wgcna <- wgcna_dat %>% filter(Gene %in% targets)
  module_stats <- target_in_wgcna %>% count(ModuleColor) %>% filter(ModuleColor != "grey") %>% arrange(desc(n))
  top_modules <- module_stats %>% filter(n >= 5) %>% head(5) %>% pull(ModuleColor)
  
  if(length(top_modules) == 0) top_modules <- module_stats %>% head(1) %>% pull(ModuleColor)
  
  # --- 4. 모듈별 심층 분석 루프 ---
  pri_surv <- meta %>% filter(Group == "Recurrence", !is.na(OS_Time), OS_Time > 0, !is.na(OS_Status))
  
  for(mod in top_modules) {
    message(paste0("\n>>> 📦 Processing Module: ", mod))
    
    curr_dir <- file.path(module_root, paste0("Module_", mod))
    dir.create(curr_dir, showWarnings = FALSE)
    
    #  [FIX] Plot 전용 폴더 생성
    plot_dir <- file.path(curr_dir, "_Module_Plots")
    dir.create(plot_dir, showWarnings = FALSE)
    
    mod_genes <- wgcna_dat %>% filter(ModuleColor == mod) %>% pull(Gene)
    mod_genes_valid <- intersect(mod_genes, rownames(expr))
    
    # (A) Enrichment
    tryCatch({
      mod_entrez <- bitr(mod_genes, fromType="SYMBOL", toType="ENTREZID", OrgDb=org.Hs.eg.db)$ENTREZID
      if(length(mod_entrez) > 0) {
        ego <- enrichGO(mod_entrez, OrgDb=org.Hs.eg.db, ont="BP", pvalueCutoff=0.05, readable=TRUE)
        if(!is.null(ego) && nrow(ego) > 0) {
          write_xlsx(as.data.frame(ego), file.path(curr_dir, "Enrichment_GO_BP.xlsx"))
          ggsave(file.path(plot_dir, "Plot_Enrichment_GO_Dot.pdf"), dotplot(ego, showCategory=15), w=8, h=6)
          try({ ggsave(file.path(plot_dir, "Plot_Enrichment_GO_Net.pdf"), cnetplot(ego, showCategory=5), w=10, h=8) }, silent=TRUE)
        }
        
        ekegg <- enrichKEGG(mod_entrez, organism='hsa', pvalueCutoff=0.05)
        if(!is.null(ekegg) && nrow(ekegg) > 0) {
          ekegg <- setReadable(ekegg, OrgDb=org.Hs.eg.db, keyType="ENTREZID")
          write_xlsx(as.data.frame(ekegg), file.path(curr_dir, "Enrichment_KEGG.xlsx"))
        }
      }
    }, error=function(e) message(paste("    !! Enrichment Error:", e$message)))
    
    # (B) Module Score & Survival
    if(length(mod_genes_valid) > 3) {
      target_samps <- meta %>% filter(Group %in% c("Normal", "Recurrence")) %>% pull(Sample) %>% intersect(colnames(expr))
      mat_mod <- t(scale(t(expr[mod_genes_valid, target_samps])))
      mod_score <- colMeans(mat_mod, na.rm=TRUE)
      df_score <- data.frame(Sample = names(mod_score), Score = mod_score) %>%
        left_join(meta %>% dplyr::select(Sample, Group, OS_Time, OS_Status), by="Sample")
      
      # Comparison Plot
      p_box <- ggplot(df_score, aes(x=Group, y=Score, fill=Group)) +
        geom_boxplot(outlier.shape=NA, alpha=0.7) +
        scale_fill_manual(values=c("Normal"="#377EB8", "Recurrence"="#E41A1C")) +
        stat_compare_means(method="t.test", label="p.signif", label.x=1.5, size=6) +
        theme_bw() + labs(title=paste("Module Activity:", mod), y="Module Eigengene Score (Z-score)")
      ggsave(file.path(plot_dir, "Plot_Module_Score_Boxplot.pdf"), p_box, w=5, h=6)
      
      # Survival
      df_surv <- df_score %>% filter(Group == "Recurrence", !is.na(OS_Time), OS_Time > 0, !is.na(OS_Status))
      if(nrow(df_surv) > 10) {
        tryCatch({
          res_cox <- coxph(Surv(OS_Time, OS_Status) ~ Score, data=df_surv)
          s_cox <- summary(res_cox)
          cut_val <- median(df_surv$Score, na.rm=TRUE)
          df_surv$Strata <- factor(ifelse(df_surv$Score > cut_val, "High Score", "Low Score"), levels = c("Low Score", "High Score"))
          fit_km <- survfit(Surv(OS_Time, OS_Status) ~ Strata, data=df_surv)
          
          p_km <- ggsurvplot(fit_km, data=df_surv, pval=TRUE, risk.table=TRUE, palette=c("#377EB8", "#E41A1C"),
                             legend.labs = c("Low Score", "High Score"), title=paste("Survival by Module:", mod), ggtheme=theme_bw())
          pdf(file.path(plot_dir, "Plot_Module_Survival_KM.pdf"), w=6, h=7)
          print(p_km)
          dev.off()
        }, error=function(e) NULL)
      }
    }
    
    # (E) Hub Gene Analysis
    mod_dat_wgcna <- wgcna_dat %>% filter(ModuleColor == mod)
    mm_col <- paste0("MM", mod); gs_col <- grep("GS\\.", colnames(mod_dat_wgcna), value=TRUE)[1]
    
    if(mm_col %in% colnames(mod_dat_wgcna) && !is.na(gs_col)) {
      mod_dat_wgcna$MM_Val <- as.numeric(mod_dat_wgcna[[mm_col]])
      mod_dat_wgcna$GS_Val <- abs(as.numeric(mod_dat_wgcna[[gs_col]]))
      top_hubs <- mod_dat_wgcna %>% arrange(desc(MM_Val + GS_Val)) %>% head(20) %>% pull(Gene)
      mod_dat_wgcna$Is_Hub <- ifelse(mod_dat_wgcna$Gene %in% top_hubs, "Top 20 Hub", "Other")
      
      p_hub <- ggplot(mod_dat_wgcna, aes(x=MM_Val, y=GS_Val)) +
        geom_point(aes(color=Is_Hub, size=Is_Hub), alpha=0.7) +
        scale_color_manual(values=c("Top 20 Hub"="red", "Other"="grey")) +
        scale_size_manual(values=c("Top 20 Hub"=3, "Other"=1)) +
        geom_text_repel(data=subset(mod_dat_wgcna, Is_Hub=="Top 20 Hub"), aes(label=Gene), size=3, max.overlaps=Inf) +
        theme_bw() + labs(title=paste("Hub Analysis:", mod))
      ggsave(file.path(plot_dir, "Plot_Module_Hub_Analysis.pdf"), p_hub, w=7, h=6)
      
      write_xlsx(mod_dat_wgcna %>% arrange(desc(MM_Val)), file.path(curr_dir, "Hub_Genes_List_Sorted.xlsx"))
    }
  }
  
  
  message("\n✅ [Script 4.9.6] Module Deep Dive Completed with Separated Plots.")
  
  
  
  
  ### ======================================================================================= ###
  ### Script 4.9.7: DEG 기반 Survival Screening - v42.1 (Select Fixed)                        ###
  ### [기능] Q1~Q4 모든 4분면에 대해 Forest Plot, Heatmap, KM Plot, Excel을 전부 생성         ###
  ### ======================================================================================= ###
  
  # --- 0. 라이브러리 로드 ---
  message("--- [Script 4.9.7 v42.1] True Complete Analysis Started ---")
  suppressMessages({
    library(tidyverse); library(data.table); library(writexl); library(readxl)
    library(survival); library(survminer); library(ggplot2); library(ggrepel)
    library(pheatmap); library(viridis); library(gridExtra)
  })
  
  # --- 1. 경로 및 데이터 로드 ---
  # [FIX-PATH] P-12 가 data_dir 에 암종 폴더를 추가했으므로 root_dir 도 맞춘다. #   Part 1 저장 경로: main_output_dir / COHORT_PLAN$cancer / 0_Base_Data 
  root_dir <- "D:/Combined_Analysis_Results_v26_Normal-Recurrence DEG-ML(NR개량r)"
  if(!dir.exists(root_dir)) stop("!!! Root Directory not found. Run Script 1 first.")
  
  data_dir <- file.path(root_dir, "0_Base_Data")
  track_name <- if(exists("curr_set")) paste0("01_DEG_POOL_", curr_set) else "01_DEG_POOL"
  
  current_path <- file.path(root_dir, paste0("Result_", track_name))
  
  # 결과 저장 폴더 생성 (v42)
  surv_deg_dir <- file.path(current_path, "13_Ultimate_Advanced_Analysis", "7_DEG_Survival_All_Quadrants")
  dir.create(surv_deg_dir, recursive = TRUE, showWarnings = FALSE)
  
  # 데이터 로드
  message("-> Loading Data...")
  meta <- if(exists("curr_set")) readRDS(file.path(data_dir, paste0("Combined_Meta_", curr_set, ".rds"))) else readRDS(file.path(data_dir, "Combined_Meta_TRAIN.rds")) # 수정됨
  expr <- if(exists("curr_set")) readRDS(file.path(data_dir, paste0("Combined_Expr_", curr_set, ".rds"))) else readRDS(file.path(data_dir, "Combined_Expr_TRAIN.rds")) # 수정
  
  # ID 매칭 보정
  if(!"Sample" %in% colnames(meta)) {
    if("Sample_ID" %in% colnames(meta)) meta <- meta %>% dplyr::rename(Sample=Sample_ID)
    else meta <- meta %>% rownames_to_column("Sample")
  }
  meta$Sample <- gsub("\\.", "-", meta$Sample)
  colnames(expr) <- gsub("\\.", "-", colnames(expr))
  
  # Survival 데이터 정제 (Primary Only)
  pri_surv <- meta %>% 
    filter(Group == "Recurrence", !is.na(OS_Time), OS_Time > 0, !is.na(OS_Status)) %>%
    mutate(OS_Time = as.numeric(as.character(OS_Time)),
           OS_Status = as.numeric(as.character(OS_Status)))
  
  
  # --- 2. DEG 결과 로드 및 분류 ---
  deg_file <- file.path(current_path, "1_DEG_Volcano", "DEG_Results.tsv")
  deg_res <- fread(deg_file)
  
  # 기존 head(500) 제거 → 자연 분포 전체 사용
  up_genes <- deg_res %>% 
    filter(Significance == "Upregulated") %>% 
    arrange(adj.P.Val) %>% 
    pull(Gene)
  down_genes <- deg_res %>% 
    filter(Significance == "Downregulated") %>% 
    arrange(adj.P.Val) %>% 
    pull(Gene)
  
  up_genes <- intersect(up_genes, rownames(expr))
  down_genes <- intersect(down_genes, rownames(expr))
  
  message(sprintf("-> Screening: %d UP + %d DOWN = %d genes (natural distribution)", 
                  length(up_genes), length(down_genes), length(up_genes) + length(down_genes)))
  
  
  # --- 3. Survival Screening 함수 ---
  # run_survival_screen 함수 내부 수정
  run_survival_screen <- function(gene_list, label) {
    # 공변량 (Script 8과 동일)
    covariates <- intersect(c("Age", "Radio_Therapy", "Chemo_Therapy"), colnames(pri_surv))
    
    res_list <- list()
    for(g in gene_list) {
      tryCatch({
        sdf <- pri_surv %>% mutate(Expr = as.numeric(expr[g, Sample]))
        
        formula_str <- paste("Surv(OS_Time, OS_Status) ~ Expr",
                             if(length(covariates) > 0) paste("+", paste(covariates, collapse=" + ")) else "")
        fit_cox <- coxph(as.formula(formula_str), data = sdf)
        s_cox <- summary(fit_cox)
        
        res_list[[g]] <- data.frame(
          Gene = g,
          HR = s_cox$conf.int[1, 1],
          HR_Lower = s_cox$conf.int[1, 3],
          HR_Upper = s_cox$conf.int[1, 4],
          P_Value = s_cox$coefficients[1, 5],   # 첫 번째 변수 (Expr) P-value
          Category = label
        )
      }, error = function(e) NULL)
    }
    return(bind_rows(res_list))
  }
  
  # --- 4. 분석 실행 및 4분면 정의 ---
  message("... Running Cox Regression ...")
  
  # (4-1) UP/DOWN 각각 Cox screening 실행
  up_res   <- run_survival_screen(up_genes,   "Upregulated")
  down_res <- run_survival_screen(down_genes, "Downregulated")
  
  # (4-2) 통합
  full_res <- bind_rows(up_res, down_res)
  
  # 💡 [하이브리드 패치] 만약 외부 검증셋에 유의한 DEG가 없어 테이블이 비어 있다면, 구조(Structure)를 보존하여 크래시 방지
  if(is.null(full_res) || nrow(full_res) == 0) {
    message("   ⚠️ [Warning] 유의한 DEG가 존재하지 않아 빈 예후 스크리닝 테이블 구조를 생성합니다.")
    full_res <- data.frame(
      Gene = character(),
      HR = numeric(),
      HR_Lower = numeric(),
      HR_Upper = numeric(),
      P_Value = numeric(),
      Category = character(),
      stringsAsFactors = FALSE
    )
  }
  
  # (4-3) Risk_Type 분류 (HR + P_Value 기준)
  full_res <- full_res %>%
    mutate(Risk_Type = case_when(
      P_Value < 0.05 & HR > 1 ~ "Significant High Risk",
      P_Value < 0.05 & HR < 1 ~ "Significant Low Risk",
      TRUE                    ~ "Non-Significant"
    ))
  
  # (4-4) Quadrant 분류
  full_res <- full_res %>%
    mutate(Quadrant = case_when(
      Category == "Upregulated"   & Risk_Type == "Significant High Risk" ~ "Q1_Up_HighRisk",
      Category == "Upregulated"   & Risk_Type == "Significant Low Risk"  ~ "Q2_Up_LowRisk",
      Category == "Downregulated" & Risk_Type == "Significant High Risk" ~ "Q3_Down_HighRisk",
      Category == "Downregulated" & Risk_Type == "Significant Low Risk"  ~ "Q4_Down_LowRisk",
      TRUE                                                                ~ "Non_Significant"
    ))
  
  
  
  
  # ======================================================================================= #
  # [Part 1] Excel Export
  # ======================================================================================= #
  message("-> Saving Excel Report...")
  excel_list <- list(
    "01_Summary"       = full_res %>% filter(Quadrant!="Non_Significant") %>% group_by(Quadrant) %>% count(),
    "02_All_Results"   = full_res %>% arrange(P_Value),
    "03_Q1_Up_High"    = full_res %>% filter(Quadrant == "Q1_Up_HighRisk") %>% arrange(P_Value),
    "04_Q2_Up_Low"     = full_res %>% filter(Quadrant == "Q2_Up_LowRisk") %>% arrange(P_Value),
    "05_Q3_Down_High"  = full_res %>% filter(Quadrant == "Q3_Down_HighRisk") %>% arrange(P_Value),
    "06_Q4_Down_Low"   = full_res %>% filter(Quadrant == "Q4_Down_LowRisk") %>% arrange(P_Value)
  )
  write_xlsx(excel_list, file.path(surv_deg_dir, "Final_Complete_Report.xlsx"))
  
  
  # ======================================================================================= #
  # [Part 2] Overview Plots
  # ======================================================================================= #
  message("-> Generating Overview Plots...")
  
  # [FIXED HERE] dplyr::select 사용으로 충돌 해결
  plot_dat <- full_res %>% left_join(deg_res %>% dplyr::select(Gene, logFC), by="Gene")
  
  quad_colors <- c("Q1_Up_HighRisk"="#E41A1C", "Q2_Up_LowRisk"="#FF7F00", 
                   "Q3_Down_HighRisk"="#984EA3", "Q4_Down_LowRisk"="#377EB8", "Non_Significant"="grey90")
  
  # 💡 [하이브리드 패치] 검출된 유전자가 최소 1개 이상 존재할 때만 시각화 드로잉 실행
  if(nrow(full_res) > 0) {
    # 1. Scatter
    p_quad <- ggplot(plot_dat, aes(x=logFC, y=log2(HR), color=Quadrant)) +
      geom_point(alpha=0.7, size=2.5) + geom_hline(yintercept=0, linetype="dashed") + geom_vline(xintercept=0, linetype="dashed") +
      scale_color_manual(values=quad_colors) +
      geom_text_repel(data=subset(plot_dat, Quadrant != "Non_Significant"), aes(label=Gene), size=3, max.overlaps=15) +
      theme_bw() + labs(title="1. Quadrant Scatter Plot", x="LogFC", y="Log2 HR")
    ggsave(file.path(surv_deg_dir, "1_Quadrant_Scatter.jpg"), p_quad, width=9, height=8)
    
    # 2. Bar Plot
    summary_quad <- full_res %>% filter(Quadrant != "Non_Significant") %>% group_by(Quadrant) %>% count()
    p_bar <- ggplot(summary_quad, aes(x=Quadrant, y=n, fill=Quadrant)) +
      geom_bar(stat="identity") + geom_text(aes(label=n), vjust=-0.5) +
      scale_fill_manual(values=quad_colors) + theme_bw() + theme(axis.text.x = element_text(angle=45, hjust=1)) +
      labs(title="2. Gene Counts by Quadrant")
    ggsave(file.path(surv_deg_dir, "2_Summary_Bar_Plot.jpg"), p_bar, width=6, height=6)
  } else {
    message("   -> ⚠️ 유의한 스크린 유전자가 없어 개요 플롯(Scatter/Bar) 생성을 건너뜁니다.")
  }
  
  
  # ======================================================================================= #
  # [Part 3] Forest Plots (Loop for All Quadrants)
  # ======================================================================================= #
  message("-> Generating Forest Plots for ALL Quadrants...")
  
  plot_forest_quad <- function(target_df, q_name, filename, color_code) {
    if(nrow(target_df) == 0) return()
    
    # Top 20 by P-value
    top_genes <- target_df %>% arrange(P_Value) %>% head(20)
    
    p <- ggplot(top_genes, aes(x=HR, y=reorder(Gene, HR))) +
      geom_point(size=3, color=color_code) +
      geom_errorbarh(aes(xmin=HR_Lower, xmax=HR_Upper), height=0.3) +
      geom_vline(xintercept = 1, linetype="dashed") +
      theme_bw() +
      labs(title=paste("Forest Plot:", q_name), x="Hazard Ratio (95% CI)", y="Gene")
    
    ggsave(file.path(surv_deg_dir, filename), p, width=6, height=8)
  }
  
  # 4개의 Forest Plot 생성
  plot_forest_quad(full_res %>% filter(Quadrant=="Q1_Up_HighRisk"), "Q1 (Up & High Risk)", "3_Forest_Q1.jpg", "#E41A1C")
  plot_forest_quad(full_res %>% filter(Quadrant=="Q2_Up_LowRisk"), "Q2 (Up & Low Risk)", "3_Forest_Q2.jpg", "#FF7F00")
  plot_forest_quad(full_res %>% filter(Quadrant=="Q3_Down_HighRisk"), "Q3 (Down & High Risk)", "3_Forest_Q3.jpg", "#984EA3")
  plot_forest_quad(full_res %>% filter(Quadrant=="Q4_Down_LowRisk"), "Q4 (Down & Low Risk)", "3_Forest_Q4.jpg", "#377EB8")
  
  
  # ======================================================================================= #
  # [Part 4] Heatmaps (Loop for All Quadrants)
  # ======================================================================================= #
  message("-> Generating Heatmaps for ALL Quadrants...")
  
  # 이 함수 정의 부분이 지워져서 에러가 났습니다. 다시 채워 넣습니다!
  plot_heatmap_quad <- function(target_df, q_name, filename) {
    if(nrow(target_df) < 3) return()
    
    # Top 20 Genes
    top_genes <- target_df %>% arrange(P_Value) %>% head(20) %>% pull(Gene)
    hm_dat <- expr[top_genes, pri_surv$Sample]
    
    # Sort samples by first gene
    ord <- order(as.numeric(hm_dat[1,]))
    hm_dat <- hm_dat[, ord]
    
    anno_col <- data.frame(Status = factor(pri_surv$OS_Status[ord], labels=c("Alive", "Dead")))
    rownames(anno_col) <- colnames(hm_dat)
    
    pdf(file.path(surv_deg_dir, filename), width=10, height=6)
    pheatmap(hm_dat, scale="row", cluster_cols=FALSE, cluster_rows=TRUE, show_colnames=FALSE,
             annotation_col=anno_col, annotation_colors=list(Status=c("Alive"="blue","Dead"="red")),
             color=colorRampPalette(c("navy", "white", "firebrick3"))(100),
             main=paste("Expression Heatmap:", q_name))
    dev.off()
  }
  
  plot_heatmap_quad(full_res %>% filter(Quadrant=="Q1_Up_HighRisk"), "Q1 (Up & High Risk)", "4_Heatmap_Q1.pdf")
  plot_heatmap_quad(full_res %>% filter(Quadrant=="Q2_Up_LowRisk"), "Q2 (Up & Low Risk)", "4_Heatmap_Q2.pdf")
  plot_heatmap_quad(full_res %>% filter(Quadrant=="Q3_Down_HighRisk"), "Q3 (Down & High Risk)", "4_Heatmap_Q3.pdf")
  plot_heatmap_quad(full_res %>% filter(Quadrant=="Q4_Down_LowRisk"), "Q4 (Down & Low Risk)", "4_Heatmap_Q4.pdf")
  
  # ======================================================================================= #
  # [Part 5] KM Plots (Loop for All Quadrants)
  # ======================================================================================= #
  message("-> Generating KM Plots for ALL Quadrants...")
  
  plot_km_grid <- function(target_df, title_sub, filename, color_set) {
    if(nrow(target_df) == 0) return()
    genes <- target_df %>% arrange(P_Value) %>% head(4) %>% pull(Gene)
    pl <- list()
    for(g in genes) {
      sdf <- pri_surv %>% mutate(Expr = as.numeric(expr[g, Sample]))
      cut <- median(sdf$Expr, na.rm=T)
      sdf$Strata <- ifelse(sdf$Expr > cut, "High", "Low")
      fit <- survfit(Surv(OS_Time, OS_Status) ~ Strata, data=sdf)
      pl[[g]] <- ggsurvplot(fit, data=sdf, pval=TRUE, title=paste(g, title_sub),
                            palette=color_set, risk.table=FALSE, ggtheme=theme_bw())
    }
    if(length(pl) > 0) {
      pg <- arrange_ggsurvplots(pl, print=FALSE, ncol=2, nrow=2)
      ggsave(file.path(surv_deg_dir, filename), pg, width=10, height=10)
    }
  }
  
  plot_km_grid(full_res %>% filter(Quadrant=="Q1_Up_HighRisk"), "(Q1)", "5_KM_Q1.jpg", c("red","blue"))
  plot_km_grid(full_res %>% filter(Quadrant=="Q2_Up_LowRisk"), "(Q2)", "5_KM_Q2.jpg", c("blue","red"))
  plot_km_grid(full_res %>% filter(Quadrant=="Q3_Down_HighRisk"), "(Q3)", "5_KM_Q3.jpg", c("red","blue"))
  plot_km_grid(full_res %>% filter(Quadrant=="Q4_Down_LowRisk"), "(Q4)", "5_KM_Q4.jpg", c("blue","red"))
  
  
  message("\n✅ [Script 4.9.7 v42.1] True Complete Analysis Finished!")
  
  
  
  ### ======================================================================================= ###
  ### Script 4.9.9: Baseline Overall Survival (Primary Cohort) - v1.0                         ###
  ### [기능] 전체 Primary 환자군의 중앙 생존기간(Median OS) 및 통합 생존 곡선 생성            ###
  ### ======================================================================================= ###
  
  # --- 0. 라이브러리 로드 ---
  message("--- [Script 4.9.9] Analyzing Cohort Baseline Survival ---")
  suppressMessages({
    library(tidyverse); library(survival); library(survminer)
    library(writexl); library(gridExtra)
  })
  
  # --- 1. 설정 및 데이터 로드 ---
  # [FIX-PATH] P-12 가 data_dir 에 암종 폴더를 추가했으므로 root_dir 도 맞춘다. #   Part 1 저장 경로: main_output_dir / COHORT_PLAN$cancer / 0_Base_Data 
  root_dir <- "D:/Combined_Analysis_Results_v26_Normal-Recurrence DEG-ML(NR개량r)" 
  if(!dir.exists(root_dir)) stop("!!! Root Directory not found. Run Script 1 first.")
  
  data_dir <- file.path(root_dir, "0_Base_Data")
  track_name <- if(exists("curr_set")) paste0("01_DEG_POOL_", curr_set) else "01_DEG_POOL"
  
  current_path <- file.path(root_dir, paste0("Result_", track_name))
  
  # 결과 저장 폴더
  base_surv_dir <- file.path(current_path, "13_Ultimate_Advanced_Analysis", "99_Baseline_Cohort_Survival")
  dir.create(base_surv_dir, recursive = TRUE, showWarnings = FALSE)
  
  # 데이터 로드
  message("-> Loading Data...")
  meta <- if(exists("curr_set")) readRDS(file.path(data_dir, paste0("Combined_Meta_", curr_set, ".rds"))) else readRDS(file.path(data_dir, "Combined_Meta_TRAIN.rds"))
  
  # ID 매칭 및 데이터 정제
  if(!"Sample" %in% colnames(meta)) {
    if("Sample_ID" %in% colnames(meta)) meta <- meta %>% dplyr::rename(Sample = Sample_ID)
    else meta <- meta %>% rownames_to_column("Sample")
  }
  meta$Sample <- gsub("\\.", "-", meta$Sample)
  
  # --- 2. Primary Tumor 데이터 필터링 ---
  # (정상 샘플은 제외하고, 생존 정보가 있는 Primary 샘플만 선택)
  pri_surv <- meta %>% 
    filter(Group == "Recurrence") %>%
    mutate(OS_Time = as.numeric(as.character(OS_Time)),
           OS_Status = as.numeric(as.character(OS_Status))) %>%
    filter(!is.na(OS_Time) & OS_Time > 0 & !is.na(OS_Status))
  
  # 통계 정보 출력
  n_patients <- nrow(pri_surv)
  n_events <- sum(pri_surv$OS_Status == 1)
  message(paste0("-> Analysis Cohort: ", n_patients, " Patients / ", n_events, " Events (Deaths)"))
  
  
  # --- 3. 전체 생존 분석 (Kaplan-Meier for Whole Cohort) ---
  message("-> Running Kaplan-Meier Analysis (Cohort Baseline)...")
  
  # Formula에 '~ 1'을 쓰면 그룹을 나누지 않고 전체를 분석합니다.
  fit_base <- survfit(Surv(OS_Time, OS_Status) ~ 1, data = pri_surv)
  
  # (A) 중앙 생존 기간(Median OS) 추출
  med_surv <- summary(fit_base)$table["median"]
  med_surv_months <- round(med_surv / 30.4, 2) # 일(Days) -> 월(Months) 변환
  
  message(paste0("   >> Median Overall Survival: ", med_surv, " Days (approx. ", med_surv_months, " Months)"))
  
  # (B) 생존율 요약표 생성 (1년, 2년, 3년, 5년)
  times_interest <- c(365, 730, 1095, 1825) # 1, 2, 3, 5 years
  summary_times <- summary(fit_base, times = times_interest)
  
  surv_prob_df <- data.frame(
    Time_Days = summary_times$time,
    Time_Years = round(summary_times$time / 365, 1),
    Survival_Prob = round(summary_times$surv, 3),
    Lower_95CI = round(summary_times$lower, 3),
    Upper_95CI = round(summary_times$upper, 3),
    N_Risk = summary_times$n.risk
  )
  
  # 엑셀 저장
  stats_list <- list(
    "Median_OS" = data.frame(Metric = "Median OS", Days = med_surv, Months = med_surv_months, N = n_patients, Events = n_events),
    "Survival_Probability" = surv_prob_df
  )
  write_xlsx(stats_list, file.path(base_surv_dir, "Cohort_Baseline_Statistics.xlsx"))
  
  
  # --- 4. 시각화 (Publication Quality KM Plot) ---
  message("-> Generating Baseline KM Plot...")
  
  # Plot 제목에 중앙 생존기간 포함
  plot_title <- paste0("Overall Survival: Recurrent GBM Cohort (n=", n_patients, ")")
  plot_subtitle <- paste0("Median OS: ", med_surv, " days (~", med_surv_months, " months)")
  
  p_base <- ggsurvplot(fit_base, data = pri_surv,
                       conf.int = TRUE,          # 신뢰구간(음영) 표시
                       risk.table = TRUE,        # 리스크 테이블 표시
                       risk.table.height = 0.20,
                       ggtheme = theme_classic(),
                       palette = "black",        # 단일 색상 (검정)
                       xlab = "Time (Days)", 
                       ylab = "Survival Probability",
                       title = plot_title,
                       subtitle = plot_subtitle,
                       legend = "none",          # 범례 숨김 (그룹이 없으므로)
                       surv.median.line = "hv",  # 중앙값 지점 십자선 표시
                       break.time.by = 365       # x축 1년 단위 표기
  )
  
  
  
  # 저장
  pdf(file.path(base_surv_dir, "Baseline_KM_Plot.pdf"), width = 7, height = 7, onefile=FALSE)
  print(p_base)
  dev.off()
  
  jpeg(file.path(base_surv_dir, "Baseline_KM_Plot.jpg"), width = 7*300, height = 7*300, res=300)
  print(p_base)
  dev.off()
  
  
  message("\n✅ [Script 4.9.9] Baseline Survival Analysis Completed.")
  message(paste("-> Check results in:", base_surv_dir))
  
  
  
  ### ======================================================================================= ###
  ### [Script 9 v60.0] The Ultimate Defense Patch (v34.0 Pipeline 정합)                       ###
  ### [수정사항]                                                                                ###
  ###   1. root_dir 경로 수정 (Script 5/10/8 통일)                                              ###
  ###   2. Defense 1 Uni/Multi Cox: 임상 변수 자동 감지 + na.omit 안전화                       ###
  ###   3. Defense 2 GBM Verhaaek Subtypes: 신규 추가 (간소화 시그니처 기반)                   ###
  ###   4. Defense 3 Drug Resistance: GSVA 1.50+ 호환 강화 + 시그니처 확장                     ###
  ### ======================================================================================= ###
  
  message("\n--- 🛡️ [Script 9 v60.0] Activating Ultimate Defense Patch (v34.0 Compliant) ---")
  
  suppressMessages({
    required_pkgs <- c("ggalluvial", "oncoPredict")
    for(p in required_pkgs) {
      if(!requireNamespace(p, quietly = TRUE)) {
        tryCatch(install.packages(p), error = function(e) message(sprintf("   !! %s install failed", p)))
      }
    }
    
    library(tidyverse); library(survival); library(survminer)
    library(ggpubr); library(GSVA); library(writexl)
    if(requireNamespace("ggalluvial", quietly=TRUE)) library(ggalluvial)
  })
  
  # --- 1. 경로 및 데이터 연동 (v34.0 정합) ---
  # [FIX-PATH] P-12 가 data_dir 에 암종 폴더를 추가했으므로 root_dir 도 맞춘다. #   Part 1 저장 경로: main_output_dir / COHORT_PLAN$cancer / 0_Base_Data 
  root_dir <- "D:/Combined_Analysis_Results_v26_Normal-Recurrence DEG-ML(NR개량r)"   # ✅ (new) 제거
  track_name <- if(exists("curr_set")) paste0("01_DEG_POOL_", curr_set) else "01_DEG_POOL"
  current_path <- file.path(root_dir, paste0("Result_", track_name))
  adv_dir <- file.path(current_path, "13_Ultimate_Advanced_Analysis")
  
  def_dir <- file.path(adv_dir, "99_Reviewer_Defense_Modules")
  dir.create(def_dir, recursive = TRUE, showWarnings = FALSE)
  
  # 데이터 자동 로드 (메모리에 없을 경우)
  if(!exists("pri_meta_risk")) {
    risk_file <- file.path(adv_dir, "2_Survival_Analysis", "DEG_Risk_Classification.csv")
    if(file.exists(risk_file)) {
      pri_meta_risk <- read.csv(risk_file, row.names = 1)
      message("   -> Loaded pri_meta_risk from Script 8 output")
    } else {
      stop("!! pri_meta_risk not found. Run Script 8 Module 2 first.")
    }
  }
  
  if(!exists("expr")) {
    expr <- if(exists("curr_set")) readRDS(file.path(data_dir, paste0("Combined_Expr_", curr_set, ".rds"))) else readRDS(file.path(data_dir, "Combined_Expr_TRAIN.rds"))
    colnames(expr) <- gsub("\\.", "-", colnames(expr))
  }
  if(!exists("meta")) {
    meta <- if(exists("curr_set")) readRDS(file.path(data_dir, paste0("Combined_Meta_", curr_set, ".rds"))) else readRDS(file.path(data_dir, "Combined_Meta_TRAIN.rds"))
    if(!"Sample" %in% colnames(meta)) {
      if("Sample_ID" %in% colnames(meta)) meta <- meta %>% dplyr::rename(Sample = Sample_ID)
      else meta <- meta %>% rownames_to_column("Sample")
    }
    meta$Sample <- gsub("\\.", "-", meta$Sample)
  }
  
  
  ### ======================================================================================= ###
  ### [Defense 1] Univariate & Multivariate Cox Regression                                    ###
  ### [목적] Risk Score가 임상 변수와 독립적인 예후 인자임을 증명                              ###
  ### ======================================================================================= ###
  message("\n>>> 1. Running Uni/Multivariate Cox Regression (Independent Prognostic Factor) ...")
  
  tryCatch({
    # [v60.0] 임상 변수 자동 감지 — 메타데이터에 실제 존재하는 것만 사용
    potential_covariates <- c("Age", "Gender", "Grade", "IDH_status", "MGMT_status", 
                              "Radio_Therapy", "Chemo_Therapy", "KPS")
    available_covariates <- intersect(potential_covariates, colnames(pri_meta_risk))
    
    message(sprintf("   Available clinical covariates: %s", 
                    paste(available_covariates, collapse=", ")))
    
    if(length(available_covariates) == 0) {
      message("   !! No clinical covariates found. Skipping Multivariate Cox.")
    } else {
      # [FIX-B4] 생존 대상군 · 환자당 1샘플로 제한 (구: 전 군 · 반복 채취 포함 → 독립성 위반)
      .pmr <- pri_meta_risk
      .cg  <- if (exists("COX_GROUP")) COX_GROUP else "Recurrence"
      if ("Group" %in% colnames(.pmr)) .pmr <- .pmr[.pmr$Group %in% .cg, , drop = FALSE]
      .pc  <- intersect(c("PatientID", "Patient_ID_short", "Patient_ID"), colnames(.pmr))[1]
      if (!is.na(.pc)) .pmr <- .pmr[!duplicated(.pmr[[.pc]]), , drop = FALSE]
      message(sprintf("   [FIX-B4] 다변량 Cox 코호트: %s · %d 환자", paste(.cg, collapse = "+"), nrow(.pmr)))
      cox_dat <- .pmr %>%
        dplyr::select(any_of(c("OS_Time", "OS_Status", "Risk_Score", available_covariates))) %>%
        mutate(across(any_of(c("Age", "KPS", "Risk_Score")), as.numeric))
      
      # 결측치 처리: 변수별 결측률 50% 이상이면 제외
      keep_cols <- sapply(cox_dat, function(col) sum(is.na(col)) / length(col) < 0.5)
      cox_dat <- cox_dat[, keep_cols, drop = FALSE]
      cox_dat_clean <- na.omit(cox_dat)
      
      message(sprintf("   Complete cases after filtering: %d / %d (%.1f%%)",
                      nrow(cox_dat_clean), nrow(cox_dat), 
                      100 * nrow(cox_dat_clean) / nrow(cox_dat)))
      
      if(nrow(cox_dat_clean) > 30) {
        cox_vars <- setdiff(colnames(cox_dat_clean), c("OS_Time", "OS_Status"))
        
        # 1-A. Univariate Cox
        univ_results_list <- list()
        for(clin_var in cox_vars) {
          tryCatch({
            fit <- coxph(as.formula(paste('Surv(OS_Time, OS_Status) ~', clin_var)), 
                         data = cox_dat_clean)
            s <- summary(fit)
            univ_results_list[[clin_var]] <- data.frame(
              Variable = clin_var,
              P_value = signif(s$wald["pvalue"], 3),
              HR = signif(s$coef[1, 2], 3),
              HR_95CI_Lower = signif(s$conf.int[1, 3], 3),
              HR_95CI_Upper = signif(s$conf.int[1, 4], 3)
            )
          }, error = function(e) NULL)
        }
        res_univ <- bind_rows(univ_results_list)
        
        # 1-B. Multivariate Cox (Univariate에서 P<0.1 + Risk_Score 강제 포함)
        sig_vars <- res_univ %>% 
          filter(P_value < 0.1 | Variable == "Risk_Score") %>% 
          pull(Variable)
        
        if(length(sig_vars) >= 2) {
          multi_formula <- as.formula(paste('Surv(OS_Time, OS_Status) ~', 
                                            paste(sig_vars, collapse = " + ")))
          multi_model <- coxph(multi_formula, data = cox_dat_clean)
          
          # Forest Plot
          tryCatch({
            p_forest <- ggforest(multi_model, data = cox_dat_clean, 
                                 main = "Multivariate Cox Regression: Independent Prognostic Value")
            ggsave(file.path(def_dir, "1_Multivariate_Forest_Plot.pdf"), p_forest, width = 9, height = 7)
            ggsave(file.path(def_dir, "1_Multivariate_Forest_Plot.jpg"), p_forest, width = 9, height = 7, dpi = 300)
          }, error = function(e) message(sprintf("   !! Forest plot error: %s", e$message)))
          
          # 결과 정리
          x_multi <- summary(multi_model)
          res_multi <- data.frame(
            Variable = rownames(x_multi$coefficients),
            P_value = signif(x_multi$coefficients[, 5], 3),
            HR = signif(x_multi$coefficients[, 2], 3),
            HR_95CI_Lower = signif(x_multi$conf.int[, 3], 3),
            HR_95CI_Upper = signif(x_multi$conf.int[, 4], 3)
          )
          
          write_xlsx(list(
            "00_Run_Info" = data.frame(
              Item = c("Date", "Version", "N_Total", "N_Complete", "Variables_Tested", "Variables_in_Multi"),
              Value = c(as.character(Sys.time()), "v60.0",
                        nrow(cox_dat), nrow(cox_dat_clean),
                        length(cox_vars), length(sig_vars))
            ),
            "01_Univariate" = res_univ %>% arrange(P_value),
            "02_Multivariate" = res_multi %>% arrange(P_value)
          ), file.path(def_dir, "1_Uni_Multi_Cox_Results.xlsx"))
          
          # [FIX-B4] 판정은 Risk_Score 의 다변량 P 로만 (구: 조건 없이 "proved" 출력)
          .rs <- res_multi[res_multi$Variable == "Risk_Score", , drop = FALSE]
          .indep <- nrow(.rs) == 1 && isTRUE(.rs$P_value < 0.05)
          .verdict <- data.frame(
            Item = c("Risk_Score_multivariate_P", "Risk_Score_HR", "Covariates", "N_patients", "Verdict"),
            Value = c(if (nrow(.rs)) as.character(.rs$P_value) else "NA", if (nrow(.rs)) as.character(.rs$HR) else "NA",
                      paste(setdiff(sig_vars, "Risk_Score"), collapse = ", "), nrow(cox_dat_clean),
                      if (.indep) "독립 예후인자 (P<0.05)" else "독립 예후인자 아님 — 주장 금지"), stringsAsFactors = FALSE)
          writexl::write_xlsx(.verdict, file.path(def_dir, "1_Independence_Verdict.xlsx"))
          message(if (.indep) sprintf("   -> ✅ Risk_Score 독립 예후인자 (다변량 P=%s, HR=%s). Forest plot saved.", .rs$P_value, .rs$HR)
                  else sprintf("   -> ⚠️ Risk_Score 는 다변량에서 독립 예후인자가 아님 (P=%s) — '독립 예후인자' 주장 금지",
                               if (nrow(.rs)) .rs$P_value else "NA"))
        } else {
          message("   !! Insufficient significant variables for Multivariate Cox.")
          write_xlsx(list("01_Univariate" = res_univ %>% arrange(P_value)),
                     file.path(def_dir, "1_Uni_Cox_Only.xlsx"))
        }
      } else {
        message(sprintf("   !! Not enough complete cases (%d < 30) for Multivariate Cox.",
                        nrow(cox_dat_clean)))
      }
    }
  }, error = function(e) message(sprintf("   !! Defense 1 Error: %s", e$message)))
  
  
  ### ======================================================================================= ###
  ### [Defense 2 v60.0 NEW] GBM Molecular Subtype Stratification                              ###
  ### [목적] Risk Score가 GBM 분자 아형 (Proneural/Mesenchymal/Classical/Neural)과 독립적임을 증명 ###
  ### [방법] Verhaak 2010 시그니처 ssGSEA → 우세 아형 라벨링 → Risk Group과 비교                ###
  ### ======================================================================================= ###
  message("\n>>> 2. GBM Molecular Subtype Stratification (Verhaak Signature)...")
  
  tryCatch({
    # Verhaak 2010 단순화 시그니처 (각 아형 핵심 마커만)
    verhaak_sigs <- list(
      Proneural    = c("OLIG2", "DLL3", "NKX2-2", "SOX2", "ASCL1", "PDGFRA", "MYT1"),
      Mesenchymal  = c("CD44", "CHI3L1", "TIMP1", "RELB", "TRADD", "TNFRSF1A", "VIM"),
      Classical    = c("EGFR", "AKT2", "NES", "FGFR3", "NOTCH3", "JAG1", "SMO"),
      Neural       = c("NEFL", "GABRA1", "SYT1", "SLC12A5", "ATP1B2", "GRIA2")
    )
    
    # 매트릭스 존재 마커만 유지
    verhaak_valid <- lapply(verhaak_sigs, function(g) intersect(g, rownames(expr)))
    verhaak_valid <- verhaak_valid[lengths(verhaak_valid) >= 3]
    
    if(length(verhaak_valid) >= 2) {
      message(sprintf("   Verhaak subtypes available: %d / 4", length(verhaak_valid)))
      
      # ssGSEA 실행
      if(packageVersion("GSVA") >= "1.50.0") {
        param_v <- ssgseaParam(as.matrix(expr), verhaak_valid)
        verhaak_scores <- gsva(param_v)
      } else {
        verhaak_scores <- gsva(as.matrix(expr), verhaak_valid, 
                               method = "ssgsea", kcdf = "Gaussian", verbose = FALSE)
      }
      
      # 각 샘플의 우세 아형 할당 (최고 점수)
      sample_subtypes <- apply(verhaak_scores, 2, function(scores) {
        names(scores)[which.max(scores)]
      })
      
      df_subtype <- data.frame(
        Sample = names(sample_subtypes),
        Verhaak_Subtype = sample_subtypes,
        stringsAsFactors = FALSE
      )
      
      # Risk Group과 병합 (Primary 코호트만)
      df_combined <- pri_meta_risk %>%
        dplyr::select(any_of(c("Sample", "Risk_Group", "Risk_Score", "OS_Time", "OS_Status"))) %>%
        inner_join(df_subtype, by = "Sample")
      
      if(nrow(df_combined) > 10) {
        # ① Subtype × Risk Group 교차분석 (Chi-square test)
        cross_tab <- table(df_combined$Verhaak_Subtype, df_combined$Risk_Group)
        chi_test <- tryCatch(chisq.test(cross_tab), error = function(e) NULL)
        chi_p <- if(!is.null(chi_test)) signif(chi_test$p.value, 3) else NA
        
        # ② Risk Group이 아형 내에서도 예후 인자인지 확인 (Stratified KM)
        if("OS_Time" %in% colnames(df_combined) && "OS_Status" %in% colnames(df_combined)) {
          df_surv <- df_combined %>%
            filter(!is.na(OS_Time), OS_Time > 0, !is.na(OS_Status)) %>%
            mutate(OS_Time = as.numeric(OS_Time), OS_Status = as.numeric(OS_Status))
          
          if(nrow(df_surv) > 20) {
            # Risk Group × Subtype Sankey-style bar
            df_plot <- df_surv %>%
              group_by(Verhaak_Subtype, Risk_Group) %>%
              summarise(N = n(), .groups = "drop")
            
            p_sankey <- ggplot(df_plot, aes(x = Verhaak_Subtype, y = N, fill = Risk_Group)) +
              geom_bar(stat = "identity", position = "fill", color = "black", linewidth = 0.3) +
              scale_fill_manual(values = c("High-Risk" = "#E41A1C", "Low-Risk" = "#377EB8")) +
              theme_bw() +
              labs(title = "GBM Verhaak Subtype × ML Risk Group Distribution",
                   subtitle = sprintf("Chi-square test p = %s | N = %d", 
                                      as.character(chi_p), nrow(df_surv)),
                   x = "Verhaak Molecular Subtype",
                   y = "Risk Group Proportion") +
              theme(plot.title = element_text(face = "bold"),
                    axis.text.x = element_text(angle = 30, hjust = 1))
            
            ggsave(file.path(def_dir, "2A_Subtype_RiskGroup_Distribution.pdf"), p_sankey, w = 8, h = 6)
            ggsave(file.path(def_dir, "2A_Subtype_RiskGroup_Distribution.jpg"), p_sankey, w = 8, h = 6, dpi = 300)
            
            # Stratified KM: Mesenchymal 아형 (가장 예후 나쁜 아형) 내에서 Risk Group 비교
            if("Mesenchymal" %in% df_surv$Verhaak_Subtype) {
              df_mes <- df_surv %>% filter(Verhaak_Subtype == "Mesenchymal")
              if(nrow(df_mes) > 10) {
                fit_mes <- survfit(Surv(OS_Time, OS_Status) ~ Risk_Group, data = df_mes)
                p_mes_km <- ggsurvplot(fit_mes, data = df_mes, pval = TRUE,
                                       palette = c("High-Risk" = "#E41A1C", "Low-Risk" = "#377EB8"),
                                       title = "Mesenchymal Subtype: Risk Group Survival",
                                       ggtheme = theme_bw())
                pdf(file.path(def_dir, "2B_Mesenchymal_Stratified_KM.pdf"), w = 7, h = 7)
                print(p_mes_km); dev.off()
                jpeg(file.path(def_dir, "2B_Mesenchymal_Stratified_KM.jpg"), w = 7*300, h = 7*300, res = 300)
                print(p_mes_km); dev.off()
              }
            }
          }
        }
        
        # ③ 결과 엑셀 저장
        write_xlsx(list(
          "Subtype_Scores" = t(verhaak_scores) %>% as.data.frame() %>% rownames_to_column("Sample"),
          "Subtype_Assignment" = df_subtype,
          "Risk_x_Subtype_Cross" = as.data.frame.matrix(cross_tab) %>% rownames_to_column("Subtype"),
          "Combined_Data" = df_combined
        ), file.path(def_dir, "2_GBM_Subtype_Analysis.xlsx"))
        
        message(sprintf("   -> ✅ Verhaak subtype analysis complete (Chi-sq p = %s).", as.character(chi_p)))
      }
    } else {
      message("   !! Insufficient Verhaak signature genes available. Skipping.")
    }
  }, error = function(e) message(sprintf("   !! Defense 2 Error: %s", e$message)))
  
  
  ### ======================================================================================= ###
  ### [Defense 3] Drug Sensitivity Prediction (TMZ & Targeted Therapy)                        ###
  ### [v60.0] GSVA 1.50+ 호환 + 시그니처 확장 (Anti-PD1, BEV, VEGFR 추가)                      ###
  ### ======================================================================================= ###
  message("\n>>> 3. Predicting Drug Resistance Sensitivity (Expanded Panel)...")
  
  tryCatch({
    drug_res_sigs_raw <- list(
      TMZ_Resistance         = c("MGMT", "MSH2", "MSH6", "MLH1", "PMS2", "ERCC1", "BRCA1", "PARP1"),
      EGFR_Inhibitor_Resistance = c("PTEN", "PIK3CA", "AKT1", "MTOR", "IGF1R", "ERBB2"),
      Antiangiogenic_Resistance = c("VEGFA", "VEGFB", "VEGFC", "FLT1", "KDR", "HIF1A", "ANG"),
      AntiPD1_Resistance     = c("CD274", "PDCD1LG2", "JAK1", "JAK2", "B2M", "HLA-A", "STAT1"),
      Apoptosis_Evasion      = c("BCL2", "BCL2L1", "MCL1", "XIAP", "BIRC2", "BIRC3")
    )
    
    drug_res_sigs <- lapply(drug_res_sigs_raw, function(g) intersect(g, rownames(expr)))
    drug_res_sigs <- drug_res_sigs[lengths(drug_res_sigs) >= 3]
    
    if(length(drug_res_sigs) >= 1) {
      message(sprintf("   Drug resistance signatures available: %d / %d",
                      length(drug_res_sigs), length(drug_res_sigs_raw)))
      
      # GSVA 호환 분기
      if(packageVersion("GSVA") >= "1.50.0") {
        param_drug <- ssgseaParam(as.matrix(expr), drug_res_sigs)
        drug_ssgsea <- gsva(param_drug)
      } else {
        drug_ssgsea <- gsva(as.matrix(expr), drug_res_sigs, 
                            method = "ssgsea", kcdf = "Gaussian", verbose = FALSE)
      }
      
      df_drug <- t(drug_ssgsea) %>% 
        as.data.frame() %>% 
        rownames_to_column("Sample") %>%
        inner_join(pri_meta_risk %>% dplyr::select(any_of(c("Sample", "Risk_Group"))), 
                   by = "Sample") %>%
        pivot_longer(cols = names(drug_res_sigs), 
                     names_to = "Resistance_Type", values_to = "Score")
      
      if(nrow(df_drug) > 0 && "Risk_Group" %in% colnames(df_drug)) {
        p_drug <- ggplot(df_drug, aes(x = Risk_Group, y = Score, fill = Risk_Group)) +
          geom_boxplot(alpha = 0.7, outlier.shape = NA) +
          geom_jitter(width = 0.2, alpha = 0.3, size = 1) +
          scale_fill_manual(values = c("High-Risk" = "#E41A1C", "Low-Risk" = "#377EB8")) +
          facet_wrap(~Resistance_Type, scales = "free_y", ncol = 3) +
          stat_compare_means(method = "t.test", label = "p.signif", size = 5) +
          theme_bw() +
          labs(title = "Therapeutic Resistance by ML Risk Group",
               subtitle = "Higher score = higher resistance probability",
               x = "ML Risk Group", y = "Resistance Signature Score (ssGSEA)") +
          theme(legend.position = "none", 
                plot.title = element_text(face = "bold"),
                strip.text = element_text(face = "bold", size = 9))
        
        ggsave(file.path(def_dir, "3_Drug_Resistance_Signatures.pdf"), p_drug, width = 11, height = 7)
        ggsave(file.path(def_dir, "3_Drug_Resistance_Signatures.jpg"), p_drug, width = 11, height = 7, dpi = 300)
        
        # 결과 엑셀 저장
        write_xlsx(list(
          "Drug_Resistance_Scores" = t(drug_ssgsea) %>% as.data.frame() %>% rownames_to_column("Sample"),
          "Resistance_by_RiskGroup" = df_drug %>% 
            group_by(Resistance_Type, Risk_Group) %>%
            summarise(Mean = mean(Score, na.rm = TRUE),
                      SD = sd(Score, na.rm = TRUE),
                      N = n(), .groups = "drop")
        ), file.path(def_dir, "3_Drug_Resistance_Profile.xlsx"))
        
        message(sprintf("   -> ✅ Drug resistance profiling complete (%d signatures).", 
                        length(drug_res_sigs)))
      }
    } else {
      message("   !! No drug resistance signatures available. Skipping.")
    }
  }, error = function(e) message(sprintf("   !! Defense 3 Error: %s", e$message)))
  
  message("\n✅✅ [Script 9 v60.0 Complete] All 3 Defense Modules Executed.")
  message(sprintf("📂 Output: %s", def_dir))
  
  ### ======================================================================================= ###
  ### [Mantel-TME Module v2.0] Universal TME Resonance Analysis (v34.0 정합)                  ###
  ### [수정사항]                                                                                ###
  ###   1. root_dir 통일                                                                        ###
  ###   2. linkET 패키지 안전화 (install fallback)                                              ###
  ###   3. target_genes 호환성 명확화 (Script 8 v50.1 Clean Biomarkers 자동 사용)               ###
  ###   4. imm_res fallback 안전화 + 결과 엑셀 저장 추가                                        ###
  ### ======================================================================================= ###
  
  message("\n--- 🛡️ [Mantel-TME v2.0] Starting Universal TME Resonance Analysis ---")
  
  # --- 0. 라이브러리 안전 로드 ---
  suppressMessages({
    # linkET는 CRAN에 없을 수 있음 — GitHub fallback
    if(!requireNamespace("linkET", quietly = TRUE)) {
      message("   !! linkET not installed. Attempting GitHub install...")
      if(!requireNamespace("devtools", quietly = TRUE)) install.packages("devtools")
      tryCatch(
        devtools::install_github("Hy4m/linkET", force = TRUE),
        error = function(e) {
          message("   !! linkET install failed. Mantel-TME will be skipped.")
        }
      )
    }
    
    linkET_ok <- requireNamespace("linkET", quietly = TRUE)
    if(linkET_ok) library(linkET)
    
    library(ggplot2); library(dplyr); library(tibble); library(readxl); library(writexl)
  })
  
  if(!linkET_ok) {
    message("   ⚠️ linkET unavailable. Skipping Mantel-TME module.")
  } else {
    
    # --- 1. 경로 및 의존성 ---
    if(!exists("root_dir")) # [FIX-PATH] P-12 가 data_dir 에 암종 폴더를 추가했으므로 root_dir 도 맞춘다. #   Part 1 저장 경로: main_output_dir / COHORT_PLAN$cancer / 0_Base_Data 
      root_dir <- "D:/Combined_Analysis_Results_v26_Normal-Recurrence DEG-ML(NR개량r)"
    if(!exists("track_name")) track_name <- if(exists("curr_set")) paste0("01_DEG_POOL_", curr_set) else "01_DEG_POOL"
    if(!exists("current_path")) current_path <- file.path(root_dir, paste0("Result_", track_name))
    
    target_dir <- file.path(current_path, "13_Ultimate_Advanced_Analysis", 
                            "4_Immune_Network", "Mantel_Resonance")
    dir.create(target_dir, recursive = TRUE, showWarnings = FALSE)
    
    # 분석 모드 자동 감지
    if(!exists("meta")) {
      meta <- readRDS(file.path(root_dir, "0_Base_Data", "Combined_Meta_TRAIN.rds"))
      if(!"Sample" %in% colnames(meta)) {
        if("Sample_ID" %in% colnames(meta)) meta <- meta %>% dplyr::rename(Sample = Sample_ID)
        else meta <- meta %>% rownames_to_column("Sample")
      }
      meta$Sample <- gsub("\\.", "-", meta$Sample)
    }
    
    group_list <- unique(meta$Group[meta$Group %in% c("Normal", "Primary", "Recurrence")])
    mode_label <- if(length(group_list) == 2) "2-Way Contrast" else "3-Way Evolution"
    plot_title <- paste0("TME Resonance [", mode_label, "]: ", paste(group_list, collapse = " → "))
    
    message(sprintf("   Mode: %s | Groups: %s", mode_label, paste(group_list, collapse = ", ")))
    
    # --- 2. target_genes 자동 동기화 ---
    # 우선순위: (1) Script 8 target_genes 변수, (2) Clean Biomarkers 파일, (3) BPWV-28 Master Top 15
    if(exists("target_genes") && length(target_genes) >= 5) {
      message("   -> Using Script 8 target_genes (in-memory)")
      target_genes_mantel <- target_genes
    } else {
      clean_file <- file.path(current_path, "13_Ultimate_Advanced_Analysis",
                              "3_ML_Tournament", "Final_Consensus_Biomarkers_Flagged.xlsx")
      if(file.exists(clean_file)) {
        # 🚨 "01_Clean_Biomarkers" -> "Clean_Biomarkers" 로 시트명 수정 완료
        target_genes_mantel <- readxl::read_excel(clean_file, sheet = "Clean_Biomarkers") %>% pull(Gene)
        message(sprintf("   -> Loaded Clean Biomarkers from file: %d genes", length(target_genes_mantel)))
      } else {
        master_file <- file.path(current_path, "13_Ultimate_Advanced_Analysis",
                                 "3_ML_Tournament", "00_FINAL_META_MASTER_RANKING.xlsx")
        if(file.exists(master_file)) {
          target_genes_mantel <- readxl::read_excel(master_file) %>% head(15) %>% pull(Gene)
          message(sprintf("   -> Loaded 2nd-tier Top 15: %d genes", length(target_genes_mantel)))
        } else {
          stop("!! No target genes available. Run Script 5/8 first.")
        }
      }
    }
    
    if(!exists("expr")) {
      expr <- if(exists("curr_set")) readRDS(file.path(data_dir, paste0("Combined_Expr_", curr_set, ".rds"))) else readRDS(file.path(data_dir, "Combined_Expr_TRAIN.rds"))
      colnames(expr) <- gsub("\\.", "-", colnames(expr))
    }
    
    target_genes_mantel <- intersect(head(target_genes_mantel, 15), rownames(expr))
    message(sprintf("   -> Final target markers (in expr matrix): %d", length(target_genes_mantel)))
    
    # --- 3. 면역 매트릭스 준비 ---
    tryCatch({
      if(!exists("imm_res") || is.null(imm_res)) {
        message("   !! imm_res not found in memory. Re-running quanTIseq...")
        if(!requireNamespace("immunedeconv", quietly = TRUE)) {
          stop("immunedeconv not installed. Run Script 8 first.")
        }
        imm_res <- immunedeconv::deconvolute(pmax(as.matrix(2^expr - 1), 0), method = "quantiseq") %>% 
          as.data.frame()
      }
      
      # 매트릭스 변환 (sample × cell_type)
      imm_mat <- imm_res %>% column_to_rownames("cell_type") %>% t() %>% as.data.frame()
      gene_mat <- as.data.frame(t(expr[target_genes_mantel, ]))
      
      # 공통 샘플
      common_samples <- intersect(rownames(imm_mat), rownames(gene_mat))
      if(length(common_samples) < 10) {
        stop(sprintf("Insufficient common samples (%d < 10)", length(common_samples)))
      }
      
      imm_mat_sync <- imm_mat[common_samples, ]
      gene_mat_sync <- gene_mat[common_samples, ]
      
      # NA/0-variance 컬럼 제거
      # [교정] NA 발생 유닛이 var 연산을 타고 전파되어 컬럼을 모두 유실(0 immune cells)시키는 버그 방지 [1]
      imm_mat_sync <- imm_mat_sync[, colSums(is.na(imm_mat_sync)) == 0, drop = FALSE]
      if(ncol(imm_mat_sync) > 0) {
        valid_vars <- apply(imm_mat_sync, 2, function(x) sd(x, na.rm = TRUE) > 1e-9)
        imm_mat_sync <- imm_mat_sync[, valid_vars, drop = FALSE]
      }
      gene_mat_sync <- gene_mat_sync[, colSums(is.na(gene_mat_sync)) == 0 & 
                                       apply(gene_mat_sync, 2, var) > 0]
      
      message(sprintf("   -> Sync matrices: %d samples × %d immune cells × %d genes", 
                      length(common_samples), ncol(imm_mat_sync), ncol(gene_mat_sync)))
      
      # --- 4. Mantel Test ---
      # [FIX-MANTEL] spec_select 는 첫 인자(spec)의 열을 고른다. 구 코드는 spec = 면역세포(11열)를 마커 수(1:ncol(gene))로
      #   인덱싱 → 마커가 11개를 넘으면 "In index: 1." 에러, 이하이면 면역세포 앞쪽 k개를 ML_Markers 로 묶었고
      #   env(유전자)가 qcorrplot 축(면역세포)과 맞지 않았다. spec = 마커 묶음, env = 면역세포(= qcorrplot 축)가 맞다.
      #   마커 발현(log2, ComBat 후 음수 가능)에는 bray 대신 euclidean 거리.
      mantel_res <- mantel_test(gene_mat_sync, imm_mat_sync,
                                spec_select = list(ML_Markers = 1:ncol(gene_mat_sync)),
                                spec_dist = "euclidean") %>%
        mutate(
          r_group = cut(r, breaks = c(-Inf, 0.2, 0.4, Inf), 
                        labels = c("< 0.2", "0.2 - 0.4", ">= 0.4")),
          p_group = cut(p, breaks = c(-Inf, 0.01, 0.05, Inf), 
                        labels = c("< 0.01", "0.01 - 0.05", ">= 0.05"))
        )
      
      # 결과 엑셀 저장 (v60.0 신규)
      write_xlsx(list(
        "00_Run_Info" = data.frame(
          Item = c("Date", "Mode", "Groups", "N_Samples", "N_Markers", "N_ImmuneCells"),
          Value = c(as.character(Sys.time()), mode_label, 
                    paste(group_list, collapse=" → "),
                    length(common_samples), ncol(gene_mat_sync), ncol(imm_mat_sync))
        ),
        "Mantel_Results" = mantel_res
      ), file.path(target_dir, "Mantel_TME_Results.xlsx"))
      
      # --- 5. 시각화 ---
      p_final <- qcorrplot(imm_mat_sync, grid_col = "grey80", grid_size = 0.1, type = "upper") +
        geom_square() +
        geom_couple(aes(colour = p_group, size = r_group),
                    data = mantel_res, curvature = 0.15) +
        scale_fill_gradient2(low = "#3B4992FF", mid = "white", high = "#EE0000FF",
                             name = "Pearson's r") +
        scale_colour_manual(values = c("#D55E00", "#E69F00", "grey90"),
                            name = "Mantel's p") +
        scale_size_manual(values = c(0.5, 1.5, 3.0), name = "Mantel's r") +
        theme_minimal() +
        labs(title = plot_title,
             subtitle = sprintf("N = %d samples | %d markers vs %d immune cells", 
                                length(common_samples), ncol(gene_mat_sync), ncol(imm_mat_sync)))
      
      file_name <- ifelse(length(group_list) == 2, 
                          "Mantel_Network_2Way", 
                          "Mantel_Network_3Way")
      ggsave(file.path(target_dir, paste0(file_name, ".pdf")), p_final, width = 12, height = 10)
      ggsave(file.path(target_dir, paste0(file_name, ".jpg")), p_final, width = 12, height = 10, dpi = 300)
      
      message(sprintf("   ✅ Mantel-TME Analysis complete. Files saved: %s.pdf/.jpg", file_name))
      
    }, error = function(e) {
      message(sprintf("   !! Mantel-TME Error: %s", e$message))
      message("   -> Check: (1) linkET install, (2) Script 8 imm_res, (3) target_genes existence")
    })
  }
  
  ### ======================================================================================= ###
  ### [Script 7 v60.0] The Ultimate Integrated Report (v34.0 Pipeline 정합)                   ###
  ### [수정사항]                                                                                ###
  ###   1. root_dir 경로 통일 ('(new)' 제거)                                                    ###
  ###   2. 참조 파일명 4건 수정 (v34.0 실제 출력 파일과 정합)                                   ###
  ###      - Table1_Baseline_Characteristics → Table1_Baseline                                 ###
  ###      - ML_Tournament_Full_History → ML_Tournament_Leaderboard_Full                       ###
  ###      - Final_Consensus_Biomarkers.txt → _Flagged.xlsx (4-sheet format)                   ###
  ###      - Immune_Proportions → v2_Universal_Analysis/0_QUANTISEQ_Raw_Results                ###
  ###   3. v34.0 신규 시트 추가:                                                                ###
  ###      - 00_Run_Info (정책 명시)                                                            ###
  ###      - 08_Paradox_Filter (Script 8 v50.1)                                                ###
  ###      - 10B_BPWV28_Master_Ranking (Script 5 v34.0)                                        ###
  ###      - 11B_Immune_CIBERSORT (Script 8 v50.1)                                             ###
  ###      - 12_GBM_Subtype (Script 9 v60.0 Defense 2)                                         ###
  ###      - 13_Drug_Resistance (Script 9 v60.0 Defense 3)                                     ###
  ###   4. Interpretation Guide 일반화 (하드코딩된 마커명 제거 → 동적 추출)                    ###
  ### ======================================================================================= ###
  
  message("--- [Script 7 v60.0] Generating Ultimate Integrated Report (v34.0 Compliant) ---")
  
  # --- 0. 필수 라이브러리 ---
  suppressMessages({
    library(tidyverse); library(data.table); library(writexl); library(readxl); library(stringr)
  })
  
  # --- 1. 설정 및 경로 ---
  # [FIX-PATH] P-12 가 data_dir 에 암종 폴더를 추가했으므로 root_dir 도 맞춘다. #   Part 1 저장 경로: main_output_dir / COHORT_PLAN$cancer / 0_Base_Data
  root_dir <- "D:/Combined_Analysis_Results_v26_Normal-Recurrence DEG-ML(NR개량r)"   # ✅ (new) 제거
  if(!dir.exists(root_dir)) stop("!!! Root Directory not found. Check path.")
  
  track_name <- if(exists("curr_set")) paste0("01_DEG_POOL_", curr_set) else "01_DEG_POOL"
  data_dir <- file.path(root_dir, "0_Base_Data")
  current_path <- file.path(root_dir, paste0("Result_", track_name))
  adv_dir <- file.path(current_path, "13_Ultimate_Advanced_Analysis")
  
  # 시트 이름 정리 함수 (Excel 31자 제한 + 특수문자)
  clean_sheet_name <- function(name) {
    name <- str_replace_all(name, "[[:punct:]]", "_") 
    name <- str_replace_all(name, "Enrichment", "Enr")
    name <- str_replace_all(name, "Significant", "Sig")
    name <- str_replace_all(name, "Classification", "Class")
    name <- str_replace_all(name, "Characteristics", "Char")
    name <- str_replace_all(name, "Deconvolution", "Deconv")
    name <- str_replace_all(name, "Randomization", "MR")
    name <- str_replace_all(name, "Tournament", "Tourn")
    name <- str_trunc(name, 31, "right", ellipsis = "")
    return(name)
  }
  
  # 안전 로드 헬퍼
  safe_read_excel <- function(path, sheet = 1) {
    if(!file.exists(path)) return(NULL)
    tryCatch(read_excel(path, sheet = sheet), error = function(e) NULL)
  }
  safe_read_csv <- function(path) {
    if(!file.exists(path)) return(NULL)
    tryCatch(read.csv(path), error = function(e) NULL)
  }
  
  # --- 2. 통합 리포트 생성 시작 ---
  message(sprintf("\n>>> 📊 Generating v60.0 Report for: %s", track_name))
  final_report <- list()
  
  
  # ========================================================================================= #
  # [Part 0 v60.0 NEW] Run Info & Pipeline Policy
  # ========================================================================================= #
  final_report[["00_Run_Info"]] <- data.frame(
    Item = c(
      "Track", "Comparison", "Generation_Date", "Report_Version", "Pipeline_Version",
      "DEG_Criterion",
      "ML_Pool_Policy_1", "ML_Pool_Policy_2", "ML_Pool_Policy_3",
      "Paradox_Filter", "Cox_Model"
    ),
    Value = c(
      track_name, "Normal vs Recurrence", as.character(Sys.time()), 
      "v60.0 (v34.0/v3.0 정합)", "Script 5 v34.0 + Script 10 v3.0 + Script 8 v50.1 + Script 9 v60.0",
      "adj.P.Val < 0.05 & |logFC| > 1.0 (정렬 log2 공간)",
      "Natural distribution (no head limit)",
      "No force inclusion (all genes treated equally)",
      "Required markers must pass DEG naturally",
      "Direction concordance only (logFC × HR, no P-value gate)",
      "Multivariate Cox + Age/Radio_Therapy/Chemo_Therapy"
    )
  )
  message("   -> Added: 00_Run_Info (v34.0 정책 명시)")
  
  
  # ========================================================================================= #
  # [Part 1] Basic Info & Sample Details
  # ========================================================================================= #
  meta_file <- file.path(data_dir, "Combined_Meta_TRAIN.rds")
  if(file.exists(meta_file)) {
    meta <- readRDS(meta_file)
    
    if(!"Sample" %in% colnames(meta)) {
      if("Sample_ID" %in% colnames(meta)) meta <- meta %>% dplyr::rename(Sample = Sample_ID)
      else meta <- meta %>% rownames_to_column("Sample")
    }
    
    # 01. Batch × Group 상세 분포
    if(all(c("Batch", "Group") %in% colnames(meta))) {
      batch_detail <- meta %>%
        group_by(Batch, Group) %>%
        summarise(Count = n(), .groups = "drop") %>%
        pivot_wider(names_from = Group, values_from = Count, values_fill = 0)
      
      cols_to_sum <- setdiff(colnames(batch_detail), "Batch")
      batch_detail$Total <- rowSums(batch_detail[, cols_to_sum, drop = FALSE], na.rm = TRUE)
      batch_detail <- batch_detail %>% arrange(desc(Total))
      
      final_report[["01_Sample_Summary"]] <- batch_detail
      message("   -> Added: 01_Sample_Summary (Batch × Group)")
    }
  }
  
  # 02. Clinical Baseline Table (✅ 파일명 수정)
  tab1_file <- file.path(adv_dir, "1_Clinical_Table1", "Table1_Baseline.csv")
  tab1_data <- safe_read_csv(tab1_file)
  if(!is.null(tab1_data)) {
    final_report[["02_Clinical_Baseline"]] <- tab1_data
    message("   -> Added: 02_Clinical_Baseline (Table1)")
  }
  
  
  # ========================================================================================= #
  # [Part 2] Discovery — DEG & WGCNA
  # ========================================================================================= #
  deg_file <- file.path(current_path, "1_DEG_Volcano", "DEG_Results.tsv")
  if(file.exists(deg_file)) {
    deg_res <- fread(deg_file)
    
    # 03. DEG 통계 요약 (v34.0 자연 분포 명시)
    if("Significance" %in% colnames(deg_res)) {
      deg_summary <- deg_res %>% group_by(Significance) %>% summarise(Count = n())
    } else {
      deg_summary <- deg_res %>%
        mutate(Significance = case_when(
          adj.P.Val < 0.05 & logFC >  1.0 ~ "Upregulated",
          adj.P.Val < 0.05 & logFC < -1.0 ~ "Downregulated",
          TRUE ~ "NS"
        )) %>%
        group_by(Significance) %>% summarise(Count = n())
    }
    final_report[["03_DEG_Stats"]] <- deg_summary
    
    # 04. DEG 리스트 Top 5000 (엑셀 용량 고려)
    final_report[["04_DEG_List_Top5k"]] <- deg_res %>% arrange(adj.P.Val) %>% head(5000)
    message("   -> Added: 03_DEG_Stats + 04_DEG_List_Top5k")
  }
  
  # 05. DEG Pool 구축 메타 (v34.0 신규)
  deg_pool_meta_file <- file.path(adv_dir, "3_ML_Tournament", "00_DEG_Pool_Construction_Meta.xlsx")
  deg_pool_policy <- safe_read_excel(deg_pool_meta_file, sheet = "00_Build_Policy")
  deg_pool_summary <- safe_read_excel(deg_pool_meta_file, sheet = "01_Summary")
  if(!is.null(deg_pool_policy)) {
    final_report[["05_DEG_Pool_Policy"]] <- deg_pool_policy
    message("   -> Added: 05_DEG_Pool_Policy (v34.0)")
  }
  if(!is.null(deg_pool_summary)) {
    final_report[["06_DEG_Pool_Summary"]] <- deg_pool_summary
  }
  
  # 07. WGCNA Modules
  wgcna_file <- file.path(current_path, "4_WGCNA_Network", "WGCNA_Full_Results.xlsx")
  wgcna_data <- safe_read_excel(wgcna_file)
  if(!is.null(wgcna_data)) {
    final_report[["07_WGCNA_Modules"]] <- wgcna_data
    message("   -> Added: 07_WGCNA_Modules")
  }
  
  
  # ========================================================================================= #
  # [Part 3] ML Tournament (1st ML + Paradox Filter + 2nd ML)
  # ========================================================================================= #
  ml_dir <- file.path(adv_dir, "3_ML_Tournament")
  
  # 08. Paradox Filter Report (Script 8 v50.1)
  paradox_file <- file.path(adv_dir, "2_Survival_Analysis", "00_Paradox_Filter_Report.xlsx")
  paradox_data <- safe_read_excel(paradox_file)
  if(!is.null(paradox_data)) {
    final_report[["08_Paradox_Filter"]] <- paradox_data
    message("   -> Added: 08_Paradox_Filter (Script 8 Gatekeeper)")
  }
  
  # 09. ML Tournament Leaderboard (✅ 파일명 수정)
  leaderboard_file <- file.path(ml_dir, "ML_Tournament_Leaderboard_Full.xlsx")
  raw_ml <- safe_read_excel(leaderboard_file)
  if(!is.null(raw_ml)) {
    # 컬럼 재배치: 성능 지표와 튜닝 파라미터를 앞으로
    cols_priority <- c("Model", "FS", "Clf", "AUC", "Sens", "Spec", "Complexity", "Family")
    cols_exist <- intersect(cols_priority, colnames(raw_ml))
    cols_rest <- setdiff(colnames(raw_ml), cols_exist)
    
    ml_clean <- raw_ml %>% 
      dplyr::select(all_of(cols_exist), all_of(cols_rest)) %>%
      arrange(desc(AUC))
    
    final_report[["09_ML_Tourn_Leaderboard"]] <- ml_clean
    message("   -> Added: 09_ML_Tourn_Leaderboard (Readable)")
  }
  
  # 10. ML Winner Genes — Clean Biomarkers (✅ .txt → .xlsx 시트 형식 수정)
  gene_file <- file.path(ml_dir, "Final_Consensus_Biomarkers_Flagged.xlsx")
  if(file.exists(gene_file)) {
    # 🚨 "01_Clean_Biomarkers" -> "Clean_Biomarkers" 로 시트명 수정
    clean_biomarkers <- safe_read_excel(gene_file, sheet = "Clean_Biomarkers")
    if(!is.null(clean_biomarkers)) {
      final_report[["10_ML_Clean_Biomarkers"]] <- clean_biomarkers
      message("   -> Added: 10_ML_Clean_Biomarkers (Paradox-Clean)")
    }
    
    # Paradox-Dropped 추출 (Raw_Survival_Check 시트에서 직접 필터링)
    raw_surv <- safe_read_excel(gene_file, sheet = "Raw_Survival_Check")
    if(!is.null(raw_surv)) {
      paradox_dropped <- raw_surv %>% filter(Is_Paradox == TRUE)
      if(nrow(paradox_dropped) > 0) {
        final_report[["10A_Paradox_Dropped"]] <- paradox_dropped
        message("   -> Added: 10A_Paradox_Dropped")
      }
    }
  }
  
  # 10B. 2차 티어 리스트 상위 50 [2ND-TIER 261026q] (구: BPWV Master Ranking Top 50)
  master_file <- file.path(ml_dir, "00_FINAL_META_MASTER_RANKING.xlsx")
  bpwv_master <- safe_read_excel(master_file)
  if(!is.null(bpwv_master)) {
    # Top 50만 (엑셀 용량 고려)
    final_report[["10B_2ndTier_TierList_Top50"]] <- bpwv_master %>% head(50)
    message("   -> Added: 10B_2ndTier_TierList_Top50 (Top 50 of 2nd ML)")
  }
  
  # 10C. 2차 티어 리스트 요약 [2ND-TIER 261026q] — 구 BPWV<n>_Formula_Performance_Stats (수식 가중 성적표) 대체
  t2_sum <- safe_read_excel(file.path(ml_dir, "S9t_2ndTier_TierList.xlsx"), sheet = "Summary")
  if(!is.null(t2_sum)) {
    final_report[["10C_2ndTier_Summary"]] <- t2_sum
    message("   -> Added: 10C_2ndTier_Summary (tier counts · track signal · association)")
  }
  
  
  # ========================================================================================= #
  # [Part 4] Defense Modules (Script 9 v60.0 결과)
  # ========================================================================================= #
  def_dir <- file.path(adv_dir, "99_Reviewer_Defense_Modules")
  
  # 11. Uni/Multivariate Cox (Independent Prognostic Factor)
  cox_file <- file.path(def_dir, "1_Uni_Multi_Cox_Results.xlsx")
  cox_uni <- safe_read_excel(cox_file, sheet = "01_Univariate")
  cox_multi <- safe_read_excel(cox_file, sheet = "02_Multivariate")
  if(!is.null(cox_uni)) {
    final_report[["11A_Cox_Univariate"]] <- cox_uni
    message("   -> Added: 11A_Cox_Univariate")
  }
  if(!is.null(cox_multi)) {
    final_report[["11B_Cox_Multivariate"]] <- cox_multi
    message("   -> Added: 11B_Cox_Multivariate")
  }
  
  # 12. GBM Verhaak Subtype Analysis (v60.0 신규)
  subtype_file <- file.path(def_dir, "2_GBM_Subtype_Analysis.xlsx")
  subtype_cross <- safe_read_excel(subtype_file, sheet = "Risk_x_Subtype_Cross")
  if(!is.null(subtype_cross)) {
    final_report[["12_Verhaak_Subtype"]] <- subtype_cross
    message("   -> Added: 12_Verhaak_Subtype")
  }
  
  # 13. Drug Resistance Profile (v60.0 신규)
  drug_file <- file.path(def_dir, "3_Drug_Resistance_Profile.xlsx")
  drug_data <- safe_read_excel(drug_file, sheet = "Resistance_by_RiskGroup")
  if(!is.null(drug_data)) {
    final_report[["13_Drug_Resistance"]] <- drug_data
    message("   -> Added: 13_Drug_Resistance")
  }
  
  
  # ========================================================================================= #
  # [Part 5] Advanced Validation (Immune, MR, Survival Screening)
  # ========================================================================================= #
  
  # 14. Immune Deconvolution (✅ 경로 수정 — Script 8 v50.1 실제 출력)
  imm_v2_dir <- file.path(adv_dir, "4_Immune_Network", "v2_Universal_Analysis")
  imm_quantiseq <- safe_read_excel(file.path(imm_v2_dir, "0_QUANTISEQ_Raw_Results.xlsx"))
  if(!is.null(imm_quantiseq)) {
    final_report[["14_Immune_quanTIseq"]] <- imm_quantiseq
    message("   -> Added: 14_Immune_quanTIseq")
  }
  
  # 14B. CIBERSORT (v50.1 신규)
  imm_cb <- safe_read_excel(file.path(imm_v2_dir, "0_CIBERSORT_Raw_Results.xlsx"), 
                            sheet = "Cell_Fractions")
  if(!is.null(imm_cb)) {
    final_report[["14B_Immune_CIBERSORT"]] <- imm_cb
    message("   -> Added: 14B_Immune_CIBERSORT (LM22)")
  }
  
  # 14C. TLS Scores (Script 8 v50.1 Module 4.A.2)
  tls_file <- file.path(imm_v2_dir, "5_TLS_Scores_Full.xlsx")
  tls_data <- safe_read_excel(tls_file)
  if(!is.null(tls_data)) {
    final_report[["14C_TLS_Scores"]] <- tls_data
    message("   -> Added: 14C_TLS_Scores")
  }
  
  # 14D. Engine Concordance (Cross-validation across deconv methods)
  concord_file <- file.path(imm_v2_dir, "4_Engine_Concordance.xlsx")
  concord_data <- safe_read_excel(concord_file)
  if(!is.null(concord_data)) {
    final_report[["14D_Engine_Concordance"]] <- concord_data
  }
  
  # 15. MR Results (Script 8 Output)
  mr_dir <- file.path(adv_dir, "6_Mendelian_Randomization")
  mr_files <- list.files(mr_dir, pattern = "MR_Results.*\\.xlsx$", full.names = TRUE)
  if(length(mr_files) > 0) {
    mr_data <- safe_read_excel(mr_files[1])
    if(!is.null(mr_data)) {
      final_report[["15_MR_Causal_Genes"]] <- mr_data
      message(sprintf("   -> Added: 15_MR_Causal_Genes (%s)", basename(mr_files[1])))
    }
  }
  
  # 16. DEG Survival Screening (Script 4.9.7 Output)
  surv_file <- file.path(adv_dir, "7_DEG_Survival_All_Quadrants", "Final_Complete_Report.xlsx")
  surv_summary <- safe_read_excel(surv_file, sheet = 1)
  surv_all <- safe_read_excel(surv_file, sheet = "02_All_Results")
  if(!is.null(surv_summary)) {
    final_report[["16_Surv_Screen_Summary"]] <- surv_summary
    message("   -> Added: 16_Surv_Screen_Summary")
  }
  if(!is.null(surv_all)) {
    final_report[["16B_Surv_Screen_All"]] <- surv_all %>% arrange(.data[[grep("P_Adj|P_Value", colnames(.), value=TRUE)[1]]]) 
  }
  
  # 17. Baseline Cohort Survival (Script 4.9.9)
  base_surv_file <- file.path(adv_dir, "99_Baseline_Cohort_Survival", "Cohort_Baseline_Statistics.xlsx")
  base_med <- safe_read_excel(base_surv_file, sheet = "Median_OS")
  base_prob <- safe_read_excel(base_surv_file, sheet = "Survival_Probability")
  if(!is.null(base_med)) final_report[["17A_Baseline_MedianOS"]] <- base_med
  if(!is.null(base_prob)) final_report[["17B_Baseline_SurvProb"]] <- base_prob
  
  
  # ========================================================================================= #
  # [Part 6] Enrichment Highlights (Script 10 v3.0 Output)
  # ========================================================================================= #
  enr_summary_file <- file.path(adv_dir, "10_Final_Marker_Enrichment_Elite", "0_Summary", 
                                "01_Final_Enrichment_Summary.xlsx")
  enr_overview <- safe_read_excel(enr_summary_file, sheet = "04_Enrichment_Overview")
  if(!is.null(enr_overview)) {
    final_report[["18_Enr_Overview"]] <- enr_overview
    message("   -> Added: 18_Enr_Overview (3-Track: ALL / UP / DOWN)")
  }
  
  # Top KEGG / GO / Reactome 미리보기
  for(db in c("GO_BP", "KEGG", "Reactome")) {
    preview_sheet <- paste0("05_Top30_", db, "_ALL")
    preview_data <- safe_read_excel(enr_summary_file, sheet = preview_sheet)
    if(!is.null(preview_data)) {
      final_report[[paste0("18_", db, "_Top30")]] <- preview_data
    }
  }
  
  
  # ========================================================================================= #
  # [Part 7 v60.0] Interpretation Guide (일반화 — 하드코딩 마커명 제거)
  # ========================================================================================= #
  
  # 동적 마커 이름 추출 (BPWV-28 Top 5 → manuscript-ready 표현)
  top5_markers <- "TBD"
  top5_marker_list <- "TBD"
  if(!is.null(bpwv_master) && nrow(bpwv_master) >= 5) {
    top5_marker_vec <- bpwv_master %>% head(5) %>% pull(Gene)
    top5_markers <- paste(top5_marker_vec, collapse = ", ")
    top5_marker_list <- paste(sprintf("(%d) %s", seq_along(top5_marker_vec), top5_marker_vec), collapse = "; ")
  }
  
  n_clean <- if(!is.null(paradox_data)) {
    sum(paradox_data$Filter_Status == "Paradox_Clean", na.rm = TRUE)
  } else NA
  n_paradox <- if(!is.null(paradox_data)) {
    sum(paradox_data$Filter_Status == "Paradox_Detected", na.rm = TRUE)
  } else NA
  
  guide_text <- c(
    "### [Analysis Note v60.0] Result Interpretation Guide (v34.0 Pipeline) ###",
    sprintf("Generated: %s", as.character(Sys.time())),
    sprintf("Track: %s | Comparison: Normal vs Recurrence", track_name),
    "",
    "## 1. ML Pool Construction Policy (v34.0)",
    "   - DEG criteria: adj.P.Val < 0.05 & |log2 fold change| > 1",
    "   - Distribution: natural (no head limit, no UP/DOWN cap)",
    "   - Force inclusion: NONE (all genes treated equally, )",
    "   ",
    "",
    "## 2. Two-Tier ML Framework",
    "   - 1st ML: 200+ FS×CLF tournament + 12 ensembles → Grand Champion",
    "   - Paradox Filter (Gatekeeper):",
    "     - Definition: Is_Paradox = (logFC > 0 AND HR < 1) OR (logFC < 0 AND HR > 1)",
    "     - Policy: direction concordance ONLY (Cox P-value is NOT used as a gate)",
    "     - Cox model: multivariate with Age + Radio_Therapy + Chemo_Therapy covariates",
    sprintf("     - Result: %s Paradox-Clean / %s Paradox-Detected",
            as.character(n_clean), as.character(n_paradox)),
    "   - 2nd tier (261026q): tier list S/R/C - S = Cox BH<0.05 among Gatekeeper input; R = selected in the Cox-p top-k in >=60% of 200 complementary patient half-samples with HR direction agreement >=90%; C = remaining (1st-ML RF order). No re-ranking weights; the 19 trajectory formulas are annotation and association features only.",
    sprintf("     - Top 5 final markers: %s", top5_markers),
    "",
    "## 3. Mendelian Randomization Survivorship Bias",
    "   - Question: Why do some ML winners lack MR results?",
    "   - Answer: MR validation requires valid instrumental variables (eQTL SNPs).",
    "     The presence/absence of MR results reflects database availability,",
    "     NOT the only causal candidate.",
    "     A. Protein-coding genes: typically have sufficient eQTL coverage",
    "     B. ncRNAs: standard GWAS/eQTL databases have limited coverage",
    "     C. Some genes mapped but have 0 valid instrumental variables (IVs)",
    "   - Conclusion: MR-validated genes are 'verifiable' candidates,",
    "                 not necessarily the only causal ones.",
    "",
    "## 4. Two-Track Enrichment Strategy",
    "   - Question: Why analyze a broader DEG-Clean pool instead of only the top ML winners?",
    "   - Reasoning:",
    "     A. Statistical Power: Enrichment requires a minimum gene set size for stable p-values",
    "     B. Database Bias: KEGG/Reactome/GO are biased toward protein-coding genes;",
    "        ncRNA markers (if any) often map to 'Unknown ID'",
    "   - Strategy:",
    "     A. Diagnostic Markers: BPWV-28 Top 20 (minimal signature for diagnostic accuracy)",
    "     B. Pathophysiological Context: Paradox-Clean full pool (comprehensive pathway analysis)",
    "",
    "## 5. Defense Logic for Manuscript (Reviewer Anticipation)",
    "   - 'For diagnostic efficiency, the final marker panel was minimized; however,",
    "     to characterize the pathophysiological context comprehensively,",
    "     functional enrichment was performed on the entire pool of statistically significant",
    "     (adj.P.Val < 0.05, |log2FC| > 1) and biologically coherent (Paradox-Clean) genes.'",
    "",
    "## 6. Sheet Index Quick Reference",
    "   00_Run_Info               : Pipeline policy and version",
    "   01_Sample_Summary         : Batch × Group distribution",
    "   02_Clinical_Baseline      : Table 1 (demographics)",
    "   03~06_DEG_*               : DEG stats + pool construction policy",
    "   07_WGCNA_Modules          : WGCNA module assignment",
    "   08_Paradox_Filter         : Gatekeeper output (Script 8)",
    "   09_ML_Tourn_Leaderboard   : 200+ model tournament results",
    "   10_ML_Clean_Biomarkers    : 1st ML winners (Paradox-Clean)",
    "   10A_Paradox_Dropped       : 1st ML winners removed by Paradox Filter",
    "   10B_2ndTier_TierList_Top50: 2nd tier list (S/R/C, Master_Rank order, top 50)",
    "   10C_2ndTier_Summary       : 2nd tier summary (tier counts, track signal, association)",
    "   11A/B_Cox_*               : Uni/Multivariate Cox (Script 9 Defense 1)",
    "   12_Verhaak_Subtype        : GBM molecular subtype × Risk Group",
    "   13_Drug_Resistance        : TMZ/Anti-PD1/Antiangiogenic resistance scores",
    "   14_Immune_quanTIseq       : Immune deconvolution (primary engine)",
    "   14B_Immune_CIBERSORT      : LM22 22-cell deconvolution",
    "   14C_TLS_Scores            : Tertiary Lymphoid Structure analysis",
    "   14D_Engine_Concordance    : Cross-method validation",
    "   15_MR_Causal_Genes        : Mendelian Randomization results",
    "   16/16B_Surv_Screen        : DEG-wide survival screening (4 quadrants)",
    "   17A/B_Baseline_*          : Cohort baseline survival statistics",
    "   18_Enr_*                  : Functional enrichment (3-Track)",
    "   99_Interpretation_Guide   : This document"
  )
  
  final_report[["99_Interpretation_Guide"]] <- data.frame(Content = guide_text)
  message("   -> Added: 99_Interpretation_Guide (v60.0 일반화)")
  
  
  # ========================================================================================= #
  # [Final Output] 저장
  # ========================================================================================= #
  if(length(final_report) > 0) {
    # 시트명 길이/특수문자 정리
    names(final_report) <- sapply(names(final_report), clean_sheet_name)
    
    out_name <- paste0("Ultimate_Report_v60_", track_name, ".xlsx")
    out_path <- file.path(root_dir, out_name)
    write_xlsx(final_report, path = out_path)
    
    message(sprintf("\n   ✅ [SUCCESS] Report saved: %s", out_name))
    message(sprintf("   📂 Location: %s", out_path))
    message(sprintf("   📊 Total sheets: %d", length(final_report)))
    message("")
    message("   📋 Highlights:")
    message("      - 00_Run_Info             : v34.0 정책 명시 (manuscript 직결)")
    message("      - 08_Paradox_Filter       : Gatekeeper 결과 (Script 8)")
    message("      - 10B_2ndTier_TierList_Top50 : 2차 티어 리스트")
    message("      - 12_Verhaak_Subtype      : GBM 분자 아형 (v60.0 신규)")
    message("      - 14B_Immune_CIBERSORT    : LM22 면역 디콘볼루션 (v50.1 신규)")
    message("      - 99_Interpretation_Guide : 일반화된 방어 논리 (하드코딩 제거)")
  } else {
    message("   ⚠️ No data available to generate report.")
    message("      Required files (at minimum): Script 5/8/9 outputs")
  }
  
  message("\n✅ [Script 7 v60.0] Ultimate Integrated Report Generated.")
  
  ### ======================================================================================= ###
  ### [Analysis Notes v2.0] Result Interpretation Guide (v34.0 Pipeline)                      ###
  ### [수정사항]                                                                                ###
  ###   1. "1,000 High-Variance" 표현 제거 → DEG 기반 자연 분포로 갱신                          ###
  ###   2. PI3/POSTN/RN7SL3 등 옛 마커명 하드코딩 제거 → 일반화                                 ###
  ###   3. v34.0 정책 명시 (강제 편입 없음, head 리밋 없음, Paradox-only)                       ###
  ###   4. 별도 .txt 파일로도 저장 (manuscript Discussion 참조용)                               ###
  ### ======================================================================================= ###
  
  
  # --- Analysis Note 1: MR 분석 결과 해석 (Survivorship Bias) -------------------------------
  #
  # 1. [현상]
  #    - 1차 ML (토너먼트) + 2차 ML (BPWV-28) 결과로 선정된 최종 마커 N개 중,
  #      일부 마커만 Mendelian Randomization (MR) 결과가 산출됨.
  #
  # 2. [원인: 데이터 가용성 한계]
  #    MR 분석은 '유효 도구 변수(Instrumental Variable, eQTL SNP)' 확보가 필수.
  #    - A. 분석 성공한 마커:
  #       유효 eQTL(SNP) 다수 확보 → GBM 인과성 검증 가능.
  #    - B. 매핑은 되지만 분석 실패한 마커:
  #       유전자 매핑은 되었으나 MR 가정을 충족하는 유효 SNP가 0개.
  #    - C. ncRNA 계열 마커 (있는 경우):
  #       Non-coding RNA 특성상 표준 GWAS/eQTL 데이터베이스(OpenGWAS 등)에 정보 부족.
  #
  # 3. [결론]
  #    - MR 결과가 산출된 마커가 '생물학적으로 유일하게 중요한' 마커가 아님.
  #    - 현재 가용한 유전체 데이터베이스를 통해 '검증이 가능한' 마커일 뿐 (Survivorship Bias).
  #    - MR 누락 마커는 진단 정확도(AUC)와 BPWV-28 점수로 별도 평가.
  #
  # 4. [Manuscript Defense (Discussion 권장 문구)]
  #    "MR validation was attempted for all ML-selected markers. However, the analysis was
  #     only feasible for markers with sufficient eQTL coverage in public GWAS databases
  #     (OpenGWAS). Non-coding RNA markers and protein-coding genes lacking valid
  #     instrumental variables were unable to be assessed through MR. This represents a
  #     database availability limitation rather than evidence of biological insignificance."
  
  
  # --- Analysis Note 2: ML Pool 구성 정책 (v34.0) -------------------------------------------
  #
  # 1. [Enrichment 분석 대상]
  #    - DEG 풀에서 Paradox Filter를 통과한 마커 집합.
  #    - DEG 기준: adj.P.Val < 0.05 & |log2 fold change| > 1 (BH 보정).
  #    - 풀 구성 정책:
  #       A. 자연 분포 보존 (head 리밋 없음)
  #       B. UP/DOWN 강제 균형 없음
  #       C. 강제 편입 마커 없음 (14개 가설 마커도 통계 기준 통과해야 풀에 진입)
  #
  # 2. [왜 ML 최상위 마커만으로 Enrichment를 돌리지 않는가?]
  #    - A. 통계적 한계 (Statistical Power):
  #       유전자 2~5개로는 enrichment p-value 산출 불안정.
  #       Hypergeometric/Fisher's exact test에 충분한 모수 부족.
  #    - B. 데이터베이스 편향 (Database Bias):
  #       KEGG/Reactome/GO 등 주요 DB는 protein-coding 위주로 구축됨.
  #       ncRNA 마커는 매핑 시 "Unknown ID"로 손실.
  #
  # 3. [Two-Track Strategy]
  #    - A. 진단 마커 (Diagnosis): BPWV-28 Top 20
  #       → 진단 효율(AUC)을 위한 최소 마커 세트.
  #       → 임상 키트 개발 시 사용할 핵심 패널.
  #    - B. 병태생리학적 맥락 (Pathophysiological Context): Paradox-Clean 풀 전체
  #       → 통계적으로 유의(adj.P.Val<0.05, |logFC|>1)하고
  #          생물학적으로 일관(Paradox-Clean)된 전체 마커.
  #       → 질병의 분자 생리학적 메커니즘 규명.
  #
  # 4. [Manuscript Defense (Methods 권장 문구)]
  #    "For diagnostic efficiency, the final marker panel was minimized through a two-tier
  #     machine learning framework (tournament-based 1st ML + BPWV-28 meta-ensemble 2nd ML).
  #     However, to characterize the pathophysiological context comprehensively, functional
  #     enrichment was performed on the entire pool of statistically significant
  #     (adj.P.Val < 0.05, |log2 fold change| > 1) and biologically coherent (Paradox-Clean)
  #     genes. This dual-resolution approach allows reporting both a parsimonious diagnostic
  #     signature and a comprehensive biological narrative."
  
  
  # --- Optional: 별도 .txt 파일로 저장 (manuscript 참조용) ----------------------------------
  analysis_notes_text <- c(
    "### v34.0 Pipeline Analysis Notes ###",
    sprintf("Generated: %s", as.character(Sys.time())),
    "",
    "================================================================",
    "## Note 1: MR Survivorship Bias",
    "================================================================",
    "Phenomenon:",
    "  Only a subset of ML-selected markers yielded MR (Mendelian Randomization) results.",
    "",
    "Cause:",
    "  MR requires valid instrumental variables (eQTL SNPs).",
    "  - Markers with sufficient eQTL coverage → analyzable",
    "  - Markers mapped but lacking valid IVs → MR not feasible",
    "  - ncRNA markers → limited GWAS/eQTL database coverage",
    "",
    "Conclusion:",
    "  MR-validated markers are a 'verifiable subset', NOT the only causal candidates.",
    "  Database availability is a limitation, not biological insignificance.",
    "",
    "Defense (Discussion):",
    "  'MR validation was attempted for all ML-selected markers. However, the analysis",
    "   was only feasible for markers with sufficient eQTL coverage in public GWAS",
    "   databases (OpenGWAS). This represents a database availability limitation",
    "   rather than evidence of biological insignificance.'",
    "",
    "================================================================",
    "## Note 2: ML Pool Construction Policy (v34.0)",
    "================================================================",
    "DEG Criteria:",
    "  - adj.P.Val < 0.05 (BH-adjusted)",
    "  - |log2 fold change| > 1",
    "",
    "Pool Construction Policy:",
    "  - Natural distribution (no head limit, no UP/DOWN cap)",
    "  - No force inclusion (all genes equally treated)",
    " 
  ",
    "Paradox Filter Policy:",
    "  - Definition: Is_Paradox = (logFC > 0 AND HR < 1) OR (logFC < 0 AND HR > 1)",
    "  - Direction concordance only (Cox P-value is NOT used as a gate)",
    "  - Cox model: multivariate with Age + Radio_Therapy + Chemo_Therapy",
    "",
    "================================================================",
    "## Note 3: Two-Track Enrichment Strategy",
    "================================================================",
    "Track A — Diagnosis (Minimal Signature):",
    "  - Source: BPWV-28 Top 20 markers (2nd ML meta-ensemble)",
    "  - Purpose: Maximize diagnostic AUC with minimum panel size",
    "",
    "Track B — Pathophysiology (Comprehensive Context):",
    "  - Source: Entire Paradox-Clean pool (DEG + Paradox-Clean)",
    "  - Purpose: Pathway-level biological narrative",
    "",
    "Reasoning:",
    "  - Statistical Power: Enrichment requires sufficient gene set size",
    "  - Database Bias: KEGG/Reactome/GO are biased toward protein-coding genes",
    "",
    "Defense (Methods):",
    "  'For diagnostic efficiency, the final marker panel was minimized through a",
    "   two-tier machine learning framework. To characterize the pathophysiological",
    "   context comprehensively, functional enrichment was performed on the entire",
    "   pool of statistically significant (adj.P.Val < 0.05, |log2FC| > 1) and",
    "   biologically coherent (Paradox-Clean) genes. This dual-resolution approach",
    "   allows reporting both a parsimonious diagnostic signature and a comprehensive",
    "   biological narrative.'",
    "",
    "================================================================",
    "## Note 4: Force Inclusion Policy Change (v33 → v34.0)",
    "================================================================",
    "Previous (v33 and earlier):",
    "  14 candidate markers were force-included in the ML pool regardless of DEG status.",
    "",
    "Current (v34.0):",
    "  Force inclusion REMOVED. All markers must pass the same DEG criteria.",
    "",
    "Rationale:",
    "  - Avoids confirmation bias and unfair advantage to hypothesis markers",
    "  - Strengthens manuscript defense (no arbitrary inclusion claim)",
    "  - Aligns with FDA/EMA biomarker development best practices"
  )
  
  # 저장
  if(exists("current_path") && dir.exists(current_path)) {
    notes_dir <- file.path(current_path, "13_Ultimate_Advanced_Analysis", "99_Analysis_Notes")
    dir.create(notes_dir, recursive = TRUE, showWarnings = FALSE)
    writeLines(analysis_notes_text, file.path(notes_dir, "v34_Pipeline_Analysis_Notes.txt"))
    message(sprintf("✅ Analysis Notes saved: %s/v34_Pipeline_Analysis_Notes.txt", notes_dir))
  } else {
    message("!! current_path not defined. Notes printed in code comments only.")
  }
  
  # ======================================================================================= ###
  # ### [수정 완료] 개별 외부 GEO 코호트 독립 검증 및 단일 통합 벤치마크 시각화 (LOCKED)       ###
  # ### [목적] Script 5에서 TRAIN으로 확정한 모델/수식을 그대로 GEO에 적용한 결과만 재사용     ###
  # ======================================================================================= ###
  message("\n--- [Locked GEO Benchmark] Reusing Script 5 TRAIN-locked validation outputs ---")
  
  library(ggplot2)
  library(writexl)
  library(dplyr)
  library(tidyr)
  
  bench_output_dir <- file.path(adv_dir, "4_ML_Model_Evaluation", "Individual_GEO_Benchmark")
  dir.create(bench_output_dir, recursive = TRUE, showWarnings = FALSE)
  
  locked_validation_rds <- file.path(root_dir, "99_Final_Deliverables", "06_Locked_Formula_GEO_Validation.rds")
  
  if(file.exists(locked_validation_rds)) {
    locked_obj <- readRDS(locked_validation_rds)
    locked_summary <- locked_obj$locked_validation_results
    marker_sheet <- if(!is.null(locked_obj$locked_marker_validation_log)) locked_obj$locked_marker_validation_log else data.frame()
    formula_marker_ranking <- if(!is.null(locked_obj$locked_geo_formula_marker_ranking)) locked_obj$locked_geo_formula_marker_ranking else data.frame()
    formula_marker_overlap <- if(!is.null(locked_obj$locked_geo_formula_marker_overlap)) locked_obj$locked_geo_formula_marker_overlap else data.frame()
    selected_top20_markers <- if(!is.null(locked_obj$locked_geo_selected_top20_markers)) locked_obj$locked_geo_selected_top20_markers else data.frame()
    selected_top20_wide <- if(!is.null(locked_obj$locked_geo_selected_top20_wide)) locked_obj$locked_geo_selected_top20_wide else data.frame()
    
    if(!is.null(locked_summary) && nrow(locked_summary) > 0) {
      final_bench_results <- locked_summary %>%
        transmute(
          Cohort = Cohort,
          Samples = Samples,
          Normal_N = Normal_N,
          Primary_N = Primary_N,
          AUC_1st_ML = AUC_1st_ML_Locked,
          AUC_2nd_BPWV = AUC_2nd_BPWV_Locked,
          Accuracy_1st_ML = Accuracy_1st_ML_Locked,
          Accuracy_2nd_BPWV = Accuracy_2nd_BPWV_Locked,
          Sensitivity_1st_ML = Sensitivity_1st_ML_Locked,
          Sensitivity_2nd_BPWV = Sensitivity_2nd_BPWV_Locked,
          Specificity_1st_ML = Specificity_1st_ML_Locked,
          Specificity_2nd_BPWV = Specificity_2nd_BPWV_Locked,
          Role = Role,
          Metric_Scope = Metric_Scope,
          Validation_Rule = "TRAIN-locked markers/model/weights/thresholds; no GEO refit"
        )
      
      write_xlsx(
        list(
          "Summary_ROC_AUC" = final_bench_results,
          "Formula_Spec" = locked_obj$locked_formula_spec,
          "TEST_Selected_Top20_Markers" = selected_top20_markers,
          "TEST_Selected_Top20_Wide" = selected_top20_wide,
          "Marker_Level_Validation" = marker_sheet,
          "GEO_Formula_Marker_Ranking" = formula_marker_ranking,
          "GEO_Top_Marker_Overlap" = formula_marker_overlap,
          "Missing_Markers" = locked_obj$locked_missing_log,
          "Sample_Predictions" = locked_obj$locked_prediction_log
        ),
        file.path(bench_output_dir, "Individual_GEO_Validation_Report_Fixed.xlsx")
      )
      write_xlsx(
        list(
          "Summary_ROC_AUC" = final_bench_results,
          "Formula_Spec" = locked_obj$locked_formula_spec,
          "TEST_Selected_Top20_Markers" = selected_top20_markers,
          "TEST_Selected_Top20_Wide" = selected_top20_wide,
          "Marker_Level_Validation" = marker_sheet,
          "GEO_Formula_Marker_Ranking" = formula_marker_ranking,
          "GEO_Top_Marker_Overlap" = formula_marker_overlap,
          "Missing_Markers" = locked_obj$locked_missing_log,
          "Sample_Predictions" = locked_obj$locked_prediction_log
        ),
        file.path(bench_output_dir, "Individual_GEO_Validation_Report_LOCKED.xlsx")
      )
      
      plot_long <- final_bench_results %>%
        pivot_longer(cols = c(AUC_1st_ML, AUC_2nd_BPWV), names_to = "Method", values_to = "AUC") %>%
        filter(!is.na(AUC))
      
      p_individual <- ggplot(plot_long, aes(x = Cohort, y = AUC, fill = Method)) +
        geom_bar(stat = "identity", position = position_dodge(0.8), width = 0.7, color = "black") +
        geom_text(aes(label = round(AUC, 3)), position = position_dodge(0.8), vjust = -0.5, fontface = "bold", size = 3) +
        geom_hline(yintercept = 0.5, linetype = "dashed", color = "grey40") +
        scale_fill_manual(values = c("AUC_1st_ML" = "#4981BF", "AUC_2nd_BPWV" = "#E41A1C"),
                          labels = c("1st ML locked model", "2nd tier top-20 (equal weights)")) +
        theme_bw() + coord_cartesian(ylim = c(0, 1.05)) +
        labs(title = "Clinical Validation: TRAIN-Locked Formula Across GEO Cohorts",
             subtitle = "No GEO-side model fitting, marker reselection, or threshold tuning",
             x = "Dataset ID", y = "ROC-AUC Score") +
        theme(plot.title = element_text(face = "bold", size = 14),
              axis.text.x = element_text(angle = 30, hjust = 1, face = "bold"),
              legend.position = "bottom",
              legend.title = element_blank())
      
      ggsave(file.path(bench_output_dir, "Individual_GEO_Validation_Plot_Fixed.jpg"), p_individual, width = 12, height = 7, dpi = 300)
      ggsave(file.path(bench_output_dir, "Individual_GEO_Validation_Plot_LOCKED.jpg"), p_individual, width = 12, height = 7, dpi = 300)
      message("✅ [완료] 개별 GEO 검증 벤치마크를 TRAIN-locked 결과로 동기화했습니다.")
      print(final_bench_results)
    } else {
      message("⚠️ Locked validation summary is empty. Run Script 5 locked validation block first.")
    }
  } else {
    message("⚠️ Locked validation RDS not found. Run Script 5 locked validation block first.")
  }
  # -----------------------------------------------------------------------
  # ⚠️ 기존의 모든 다운스트림 본문 코드가 끝나는 지점입니다. (괄호 복구됨!)
  # -----------------------------------------------------------------------
  
  # -----------------------------------------------------------------------
  # ⚠️ 기존의 모든 다운스트림 본문 코드가 끝나는 지점입니다. (괄호 복구됨!)
  # -----------------------------------------------------------------------
  # <<<<<< 🔄 [LOOP END] 루프 닫기 중괄호 (이 괄호가 누락되어 있었습니다!)
  
  # =========================================================================
  # [3단계] 🏆 다중 코호트 전체 관통 최종 합의(Consensus) 마커 추출 및 성능 검증 (v34.0 패치)
  # =========================================================================
  message("\n--- 🏆 Starting Global Multi-Cohort Consensus Synthesis and Benchmarking ---")
  
  consensus_out_dir <- file.path(root_dir, "13_Ultimate_Advanced_Analysis", "10_Parallel_Robustness_Audit")
  dir.create(consensus_out_dir, recursive = TRUE, showWarnings = FALSE)
  
  # [수정] 뭉뚱그려진 'EXTERNAL'을 제거하고, 개별 분리 저장된 모든 GSE 데이터셋을 명시적으로 배열에 담습니다.
  # [FIX-CONS] 구 코드는 아래 6개 라벨 모두에 "같은 TRAIN 랭킹 파일" 을 읽어 합산했다.
  #   → 코호트 간 합의가 아니라 TRAIN 랭킹의 6배 복제. 코호트별 독립 랭킹이 없으므로 TRAIN 단일로 둔다.
  dataset_list <- c("TRAIN")
  
  # 루프가 TRAIN 한 번만 돌았으므로, 폴더 에러를 예방하기 위해 TRAIN 마스터 랭킹 결과 폴더를 일괄 참조합니다.
  train_folder <- "Result_01_DEG_POOL_TRAIN"
  ranking_file <- file.path(root_dir, train_folder, "13_Ultimate_Advanced_Analysis", "3_ML_Tournament", "00_FINAL_META_MASTER_RANKING.xlsx")
  
  ranking_list <- list()
  if(file.exists(ranking_file)) {
    # 모든 검증셋의 마커 기준을 학습 단계의 마스터 랭킹으로 정합합니다.
    for(set_label in dataset_list) {
      ranking_list[[set_label]] <- read_excel(ranking_file)
    }
  }
  
  if(length(ranking_list) >= 1) {   # [FIX-CONS]
    union_genes <- unique(unlist(lapply(ranking_list, function(df) df$Gene)))
    consensus_df <- data.frame(Gene = union_genes)
    for(set_label in names(ranking_list)) {
      consensus_df[[paste0("Rank_", set_label)]] <- match(consensus_df$Gene, ranking_list[[set_label]]$Gene)
    }
    
    rank_cols <- grep("^Rank_", colnames(consensus_df), value=TRUE)
    mrr_scores <- apply(consensus_df[, rank_cols, drop=FALSE], 1, function(row) {
      sum(ifelse(is.na(row), 0, 1/row)) * 100
    })
    
    consensus_df$Consensus_Score <- mrr_scores
    consensus_ranking <- consensus_df %>% arrange(desc(Consensus_Score))
    
    ultimate_20_markers <- head(consensus_ranking$Gene, 20)
    write_xlsx(list(Consensus_Ranking = consensus_ranking, 
                    Top_20_Consensus = consensus_ranking %>% head(20),
                    Note = data.frame(Note = "[FIX-CONS] Consensus_Score = TRAIN master ranking 단일 출처 (MRR x100). 다중 코호트 합의 아님")), 
               file.path(consensus_out_dir, "00_Ultimate_Consensus_Biomarkers.xlsx"))
    message("   -> ✅ 00_Ultimate_Consensus_Biomarkers.xlsx saved (TRAIN 단일 랭킹 — 다중 코호트 합의 아님).")
    
    locked_validation_rds <- file.path(root_dir, "99_Final_Deliverables", "06_Locked_Formula_GEO_Validation.rds")
    if(file.exists(locked_validation_rds)) {
      locked_obj <- readRDS(locked_validation_rds)
      locked_summary <- locked_obj$locked_validation_results
      marker_sheet <- if(!is.null(locked_obj$locked_marker_validation_log)) locked_obj$locked_marker_validation_log else data.frame()
      formula_marker_ranking <- if(!is.null(locked_obj$locked_geo_formula_marker_ranking)) locked_obj$locked_geo_formula_marker_ranking else data.frame()
      formula_marker_overlap <- if(!is.null(locked_obj$locked_geo_formula_marker_overlap)) locked_obj$locked_geo_formula_marker_overlap else data.frame()
      selected_top20_markers <- if(!is.null(locked_obj$locked_geo_selected_top20_markers)) locked_obj$locked_geo_selected_top20_markers else data.frame()
      selected_top20_wide <- if(!is.null(locked_obj$locked_geo_selected_top20_wide)) locked_obj$locked_geo_selected_top20_wide else data.frame()
      
      if(!is.null(locked_summary) && nrow(locked_summary) > 0) {
        layer_results_cons <- locked_summary %>%
          transmute(
            Layer = Cohort,
            Samples = Samples,
            Normal_N = Normal_N,
            Primary_N = Primary_N,
            AUC_1st_ML_Locked = round(AUC_1st_ML_Locked, 4),
            AUC_2nd_BPWV_Locked = round(AUC_2nd_BPWV_Locked, 4),
            AUC = AUC_2nd_BPWV_Locked,
            Validation_Rule = "TRAIN-locked formula applied to GEO; no cohort-wise refit"
          )
        
        write_xlsx(
          list(
            "Locked_Benchmark" = layer_results_cons,
            "Formula_Spec" = locked_obj$locked_formula_spec,
            "TEST_Selected_Top20_Markers" = selected_top20_markers,
            "TEST_Selected_Top20_Wide" = selected_top20_wide,
            "Marker_Level_Validation" = marker_sheet,
            "GEO_Formula_Marker_Ranking" = formula_marker_ranking,
            "GEO_Top_Marker_Overlap" = formula_marker_overlap,
            "Missing_Markers" = locked_obj$locked_missing_log
          ),
          file.path(consensus_out_dir, "01_Consensus_Final_Benchmark.xlsx")
        )
        
        plot_long_cons <- locked_summary %>%
          dplyr::select(Cohort, AUC_1st_ML_Locked, AUC_2nd_BPWV_Locked) %>%
          pivot_longer(cols = c(AUC_1st_ML_Locked, AUC_2nd_BPWV_Locked),
                       names_to = "Method", values_to = "AUC") %>%
          filter(!is.na(AUC))
        
        p_final_plot <- ggplot(plot_long_cons, aes(x = Cohort, y = AUC, fill = Method)) +
          geom_bar(stat = "identity", position = position_dodge(0.8), width = 0.7, color = "black", alpha = 0.85) +
          geom_text(aes(label = round(AUC, 3)), position = position_dodge(0.8), vjust = -0.5, fontface = "bold", size = 3) +
          geom_hline(yintercept = 0.5, linetype = "dashed", color = "grey40") +
          scale_fill_manual(values = c("AUC_1st_ML_Locked" = "#4981BF", "AUC_2nd_BPWV_Locked" = "#E41A1C"),
                            labels = c("1st ML locked model", "2nd tier top-20 (equal weights)")) +
          theme_bw() + coord_cartesian(ylim = c(0, 1.05)) +
          labs(title = "Locked Formula Performance Across Individual Cohorts",
               subtitle = "All GEO scores use TRAIN-fixed markers, models, weights, and thresholds",
               x = "Individual Cohort / Dataset ID", y = "ROC-AUC Score") +
          theme(axis.text.x = element_text(angle = 30, hjust = 1, face = "bold"),
                legend.position = "bottom",
                legend.title = element_blank())
        
        ggsave(file.path(consensus_out_dir, "02_Consensus_Benchmark_Plot.jpg"), p_final_plot, width = 11, height = 6, dpi = 300)
        message("✅ Locked multi-cohort benchmark plot saved successfully.")
      }
    } else {
      message("⚠️ Locked validation RDS not found. Run Script 5 locked validation block first.")
    }
    
    # -------------------------------------------------------------------------
    # 🌟 [Add-on] Ultimate Consensus Top 20 유전자 랭킹 바플롯 생성 및 저장
    # -------------------------------------------------------------------------
    p_consensus_genes <- ggplot(head(consensus_ranking, 20), 
                                aes(x = reorder(Gene, Consensus_Score), y = Consensus_Score, fill = Consensus_Score)) +
      geom_bar(stat = "identity", color = "black", width = 0.7) + 
      coord_flip() + 
      scale_fill_viridis_c(option = "turbo") +
      theme_bw(base_size = 12) + 
      labs(title = "Ultimate Consensus Biomarkers", 
           subtitle = "Top 20 Genes by Multi-Cohort Consensus Score (MRR)", 
           x = "Gene", y = "Consensus Score") +
      theme(legend.position = "none", plot.title = element_text(face="bold", size=14))
    
    ggsave(file.path(consensus_out_dir, "00_Ultimate_Consensus_Biomarkers_Barplot.jpg"), p_consensus_genes, width=8, height=8, dpi=300)
    ggsave(file.path(consensus_out_dir, "00_Ultimate_Consensus_Biomarkers_Barplot.pdf"), p_consensus_genes, width=8, height=8)
    message("   -> ✅ Saved: 00_Ultimate_Consensus_Biomarkers_Barplot")
    
  } else {
    message("⚠️ Not enough cohort results found to generate consensus.")
  }
  message("\n✅✅ Pipeline End reached!")
  
  
  ### ======================================================================================= ###
  ### [Script 11] Hybrid 3-Way Trajectory & Survival Canvas (v60.0 - Dual Track Edition)
  ### [기능] 무기 1(블라인드 마스터)과 무기 2(만장일치 합의)를 3-Way 궤적에 동시 투영
  ### ======================================================================================= ###
  
  message("--- 🚀 [Hybrid Pipeline] Projecting Dual-Track Winners onto 3-Way Canvas ---")
  
  suppressMessages({
    library(tidyverse)
    library(ggplot2)
    library(ggpubr)
    library(survival)
    library(survminer)
    library(readxl)
  })
  
  # -------------------------------------------------------------------------
  # 1. 폴더 경로 및 환경 설정
  # -------------------------------------------------------------------------
  # [FIX-PATH] P-12 가 data_dir 에 암종 폴더를 추가했으므로 root_dir 도 맞춘다. #   Part 1 저장 경로: main_output_dir / COHORT_PLAN$cancer / 0_Base_Data 
  root_dir <- "D:/Combined_Analysis_Results_v26_Normal-Recurrence DEG-ML(NR개량r)" 
  track_name <- if(exists("curr_set")) paste0("01_DEG_POOL_", curr_set) else "01_DEG_POOL"
  data_dir <- file.path(root_dir, "0_Base_Data")
  adv_dir <- file.path(root_dir, paste0("Result_", track_name), "13_Ultimate_Advanced_Analysis")
  
  # 메인 결과 저장 폴더 생성
  out_dir_base <- file.path(adv_dir, "99_Hybrid_N_P_R_Trajectories")
  dir.create(out_dir_base, recursive = TRUE, showWarnings = FALSE)
  
  # -------------------------------------------------------------------------
  # 2. 3-Way 데이터 로드 (Robust Fallback 엔진 장착)
  # -------------------------------------------------------------------------
  message("-> Loading 3-Way Normalized Canvas (Expression & Meta)...")
  
  path_expr_3way <- file.path(data_dir, "Combined_Expr_3WAY_FULL.rds")
  path_meta_3way <- file.path(data_dir, "Combined_Meta_3WAY.rds")
  
  # 파일 부재 시, ComBat 보정이 이미 완벽히 들어간 전수 TRAIN rds를 가교로 활용하여 즉석 복원합니다 [1, 2].
  if (file.exists(path_expr_3way) && file.exists(path_meta_3way)) {
    expr_3way <- readRDS(path_expr_3way)
    meta_3way <- readRDS(path_meta_3way)
  } else {
    message("   ⚠️ Combined_Expr_3WAY_FULL.rds not found. Using TRAIN datasets as 3-Way fallback...")
    expr_3way <- readRDS(file.path(data_dir, "Combined_Expr_TRAIN.rds"))
    meta_3way <- readRDS(file.path(data_dir, "Combined_Meta_TRAIN.rds"))
  }
  
  # ID 및 포맷 정합 처리
  if(!"Sample" %in% colnames(meta_3way)) {
    meta_3way <- meta_3way %>% rownames_to_column("Sample")
  }
  meta_3way$Sample <- gsub("\\.", "-", meta_3way$Sample)
  colnames(expr_3way) <- gsub("\\.", "-", colnames(expr_3way))
  
  meta_3way$OS_Time <- as.numeric(as.character(meta_3way$OS_Time))
  meta_3way$OS_Status <- as.numeric(as.character(meta_3way$OS_Status))
  
  # 공통 샘플 필터링으로 차원 불일치 에러 원천 차단
  common_3way <- intersect(meta_3way$Sample, colnames(expr_3way))
  meta_3way <- meta_3way %>% filter(Sample %in% common_3way)
  expr_3way <- expr_3way[, common_3way, drop = FALSE]
  
  # =========================================================================
  # 💡 [핵심 엔진] 궤적 및 생존 시각화 자동화 함수 정의
  # =========================================================================
  draw_hybrid_canvas <- function(gene_list, folder_name, plot_title_prefix) {
    
    target_dir <- file.path(out_dir_base, folder_name)
    dir.create(target_dir, showWarnings = FALSE)
    
    my_comparisons <- list(c("Normal", "Primary"), c("Primary", "Recurrence"), c("Normal", "Recurrence"))
    color_3way <- c("Normal" = "#377EB8", "Primary" = "#4DAF4A", "Recurrence" = "#E41A1C")
    
    # 1. 개별 마커 궤적 및 생존율 통합 플롯
    for(i in seq_along(gene_list)) {
      gene <- gene_list[i]
      rank_prefix <- sprintf("%02d", i) 
      
      try({
        # [A] 발현량 Boxplot
        df_plot <- data.frame(Sample = colnames(expr_3way), Expr = as.numeric(expr_3way[gene, ])) %>%
          left_join(meta_3way %>% dplyr::select(Sample, Group), by="Sample") %>%
          filter(Group %in% c("Normal", "Primary", "Recurrence")) %>%
          mutate(Group = factor(Group, levels = c("Normal", "Primary", "Recurrence")))
        
        p_box <- ggplot(df_plot, aes(x = Group, y = Expr, fill = Group)) +
          geom_violin(trim = FALSE, alpha = 0.5, color = NA) + 
          geom_boxplot(width = 0.2, outlier.shape = NA, color = "black", alpha = 0.8) + 
          geom_jitter(width = 0.1, size = 1, alpha = 0.3) + 
          scale_fill_manual(values = color_3way) + 
          stat_compare_means(comparisons = my_comparisons, method = "t.test", label = "p.signif") + 
          theme_bw(base_size = 14) + 
          labs(title = paste0("[", plot_title_prefix, "] ", rank_prefix, "_", gene, " Trajectory"), 
               x = "", y = "Log2 Expression") + 
          theme(legend.position = "none", plot.title = element_text(face="bold", size=16))
        
        # [B] Primary Survival
        df_pri <- df_plot %>% left_join(meta_3way %>% dplyr::select(Sample, OS_Time, OS_Status), by="Sample") %>%
          filter(Group == "Recurrence", !is.na(OS_Time), OS_Time > 0, !is.na(OS_Status))
        
        p_km_pri <- NULL
        if(nrow(df_pri) > 10) {
          cut_pri <- median(df_pri$Expr, na.rm=TRUE)
          df_pri$Strata <- factor(ifelse(df_pri$Expr > cut_pri, "High", "Low"), levels=c("Low", "High"))
          fit_pri <- survfit(Surv(OS_Time, OS_Status) ~ Strata, data=df_pri)
          p_km_pri <- ggsurvplot(fit_pri, data=df_pri, pval=TRUE, palette=c("#377EB8", "#E41A1C"),
                                 title="Recurrence Survival", ggtheme=theme_bw(), risk.table=FALSE)$plot
        } else { p_km_pri <- ggplot() + theme_void() + ggtitle("Recurrence OS N/A") }
        
        # [C] Recurrence Survival
        df_rec <- df_plot %>% left_join(meta_3way %>% dplyr::select(Sample, OS_Time, OS_Status), by="Sample") %>%
          filter(Group == "Recurrence", !is.na(OS_Time), OS_Time > 0, !is.na(OS_Status))
        
        p_km_rec <- NULL
        if(nrow(df_rec) > 10) {
          cut_rec <- median(df_rec$Expr, na.rm=TRUE)
          df_rec$Strata <- factor(ifelse(df_rec$Expr > cut_rec, "High", "Low"), levels=c("Low", "High"))
          fit_rec <- survfit(Surv(OS_Time, OS_Status) ~ Strata, data=df_rec)
          p_km_rec <- ggsurvplot(fit_rec, data=df_rec, pval=TRUE, palette=c("#377EB8", "#E41A1C"),
                                 title="Recurrence Survival", ggtheme=theme_bw(), risk.table=FALSE)$plot
        } else { p_km_rec <- ggplot() + theme_void() + ggtitle("Recurrence OS N/A") }
        
        # [D] 화면 통합 및 저장
        combined_plot <- ggarrange(
          p_box,
          ggarrange(p_km_pri, p_km_rec, ncol=2, labels=c("B", "C")),
          nrow=2, heights=c(1.2, 1), labels=c("A", "")
        )
        
        ggsave(file.path(target_dir, paste0(rank_prefix, "_Hybrid_", gene, ".jpg")), combined_plot, width=10, height=10, dpi=300)
        ggsave(file.path(target_dir, paste0(rank_prefix, "_Hybrid_", gene, ".pdf")), combined_plot, width=10, height=10)
        
      }, silent = TRUE)
    }
    
    # 2. 전체 트렌드 라인 한판에 그리기
    try({
      z_expr <- t(scale(t(expr_3way[gene_list, ])))
      
      trend_data <- data.frame()
      for(g in gene_list) {
        df_g <- data.frame(Sample = colnames(z_expr), Z_Score = as.numeric(z_expr[g, ])) %>%
          left_join(meta_3way %>% dplyr::select(Sample, Group), by="Sample") %>%
          filter(!is.na(Group)) %>%
          group_by(Group) %>%
          summarise(Mean = mean(Z_Score, na.rm=TRUE), SE = sd(Z_Score, na.rm=TRUE)/sqrt(n()), .groups="drop") %>%
          mutate(Gene = g)
        trend_data <- bind_rows(trend_data, df_g)
      }
      
      trend_data$Group <- factor(trend_data$Group, levels = c("Normal", "Primary", "Recurrence"))
      
      p_trend <- ggplot(trend_data, aes(x = Group, y = Mean, color = Gene, group = Gene)) + 
        geom_line(linewidth = 1, alpha = 0.5) + geom_point(size = 2.5) + theme_bw() + 
        labs(title = paste0("[", plot_title_prefix, "] Continuous Trajectory of Winners"), 
             subtitle = "Tracking average Z-score from Normal -> Primary -> Recurrence", 
             x = "Disease Progression", y = "Average Expression (Z-score)") + 
        theme(legend.position = "right", plot.title = element_text(face="bold", size=14))
      
      ggsave(file.path(target_dir, "00_All_Markers_Trend_Line.jpg"), p_trend, width=9, height=7, dpi=300)
    }, silent = TRUE)
    
    message(sprintf("   ✅ [%s] Finished plotting %d genes. Check '%s' folder.", plot_title_prefix, length(gene_list), folder_name))
  }
  
  
  # =========================================================================
  # ⚔️ [무기 1] 순수 블라인드 마스터 투영 (모든 코호트 공통)
  # =========================================================================
  message("\n-> [Track 1] Loading Baseline Master Winners (Train-Only)...")
  master_ranking_file <- file.path(adv_dir, "3_ML_Tournament", "00_FINAL_META_MASTER_RANKING.xlsx")
  
  if(file.exists(master_ranking_file)) {
    master_df <- read_excel(master_ranking_file) %>% arrange(desc(Final_Master_Score))
    ml_genes <- master_df %>% head(20) %>% pull(Gene) 
    valid_genes <- intersect(ml_genes, rownames(expr_3way))
    
    draw_hybrid_canvas(gene_list = valid_genes, 
                       folder_name = "1_Baseline_Master_Winners", 
                       plot_title_prefix = "Master")
  } else {
    message("!! Master Ranking file not found.")
  }
  
  
  # =========================================================================
  # 🛡️ [무기 2] 만장일치 합의 마커 투영
  # =========================================================================
  if(exists("curr_set") && curr_set == "TRAIN") {
    
    message("\n-> 🚀 [Track 2] Loop is on TRAIN. Activating Ultimate Consensus Winners...")
    
    consensus_file <- file.path(root_dir, "13_Ultimate_Advanced_Analysis", "10_Parallel_Robustness_Audit", "00_Ultimate_Consensus_Biomarkers.xlsx")
    
    if(file.exists(consensus_file)) {
      consensus_df <- read_excel(consensus_file) %>% arrange(desc(Consensus_Score))
      consensus_genes <- consensus_df %>% head(20) %>% pull(Gene)
      valid_consensus <- intersect(consensus_genes, rownames(expr_3way))
      
      draw_hybrid_canvas(gene_list = valid_consensus, 
                         folder_name = "2_Ultimate_Consensus_Winners", 
                         plot_title_prefix = "Consensus")
    } else {
      message("!! Consensus file not found. Make sure Script 5 Audit ran successfully.")
    }
  }
  
  message("\n✅✅ [Dual-Track Hybrid Pipeline Complete] 모든 시각화 작업이 성공적으로 종료되었습니다!")
  
  message("--- 🛡️ [Script 11.6] Activating Non-Monotonic Trajectory & Survival Explorer ---")
  
  suppressMessages({
    library(tidyverse)
    library(ggplot2)
    library(ggpubr)
    library(survival)
    library(survminer)
    library(data.table)
    library(writexl)
  })
  
  # 1. 경로 설정 (v34.0 정합)
  # [FIX-PATH] P-12 가 data_dir 에 암종 폴더를 추가했으므로 root_dir 도 맞춘다. #   Part 1 저장 경로: main_output_dir / COHORT_PLAN$cancer / 0_Base_Data
  root_dir <- "D:/Combined_Analysis_Results_v26_Normal-Recurrence DEG-ML(NR개량r)"
  track_name <- if(exists("curr_set")) paste0("01_DEG_POOL_", curr_set) else "01_DEG_POOL"
  data_dir <- file.path(root_dir, "0_Base_Data")
  current_path <- file.path(root_dir, paste0("Result_", track_name))
  out_root <- file.path(current_path, "13_Ultimate_Advanced_Analysis", "8_Non_Monotonic_Exploratory_Plots")
  dir.create(out_root, recursive = TRUE, showWarnings = FALSE)
  # 2. 데이터 로드
  meta <- if(exists("curr_set")) readRDS(file.path(data_dir, paste0("Combined_Meta_", curr_set, ".rds"))) else readRDS(file.path(data_dir, "Combined_Meta_TRAIN.rds"))
  expr <- if(exists("curr_set")) readRDS(file.path(data_dir, paste0("Combined_Expr_", curr_set, ".rds"))) else readRDS(file.path(data_dir, "Combined_Expr_TRAIN.rds"))
  
  path_expr_3way <- file.path(data_dir, "Combined_Expr_3WAY_FULL.rds")
  path_meta_3way <- file.path(data_dir, "Combined_Meta_3WAY.rds")
  
  if (file.exists(path_expr_3way) && file.exists(path_meta_3way)) {
    expr_3way <- readRDS(path_expr_3way)
    meta_3way <- readRDS(path_meta_3way)
  } else {
    expr_3way <- expr; meta_3way <- meta
  }
  
  # ID 매칭 및 정합 처리
  meta$Sample <- gsub("\\.", "-", meta$Sample); colnames(expr) <- gsub("\\.", "-", colnames(expr))
  meta_3way$Sample <- gsub("\\.", "-", meta_3way$Sample); colnames(expr_3way) <- gsub("\\.", "-", colnames(expr_3way))
  
  common_3way <- intersect(meta_3way$Sample, colnames(expr_3way))
  meta_3way <- meta_3way %>% filter(Sample %in% common_3way)
  expr_3way <- expr_3way[, common_3way, drop = FALSE]
  
  # 3. 생존 및 DEG 정보 확인
  deg_file <- file.path(current_path, "1_DEG_Volcano", "DEG_Results.tsv")
  if(!file.exists(deg_file)) stop("!! DEG Results not found. Run Script 2 first.")
  deg_res <- fread(deg_file) %>% as.data.frame()
  
  pri_surv <- meta %>% filter(Group == "Recurrence") %>%
    mutate(OS_Time = as.numeric(as.character(OS_Time)), OS_Status = as.numeric(as.character(OS_Status))) %>%
    filter(!is.na(OS_Time) & OS_Time > 0 & !is.na(OS_Status))
  pri_expr <- expr[, intersect(pri_surv$Sample, colnames(expr))]
  
  # 4. 1차 후보군 유전자들에 대한 고속 임상 예후(Cox) 계산
  message("-> [Step 1] Calculating Cox Survival profiles for top DEGs...")
  candidate_genes <- intersect(deg_res$Gene[deg_res$adj.P.Val < 0.05], rownames(pri_expr))
  
  cox_results_list <- list()
  for(g in candidate_genes) {
    try({
      sdf <- pri_surv %>% mutate(Gene_Exp = as.numeric(pri_expr[g, Sample]))
      fit <- coxph(Surv(OS_Time, OS_Status) ~ Gene_Exp, data = sdf)
      s <- summary(fit)
      cox_results_list[[g]] <- data.frame(Gene=g, HR=s$conf.int[1,1], P_Val=s$coefficients[1,5])
    }, silent=TRUE)
  }
  cox_df <- bind_rows(cox_results_list)
  
  # 5. 3-Way 발현 평균치 계산 (Normal vs Primary vs Recurrence)
  message("-> [Step 2] Calculating 3-Way Trajectory mean values...")
  
  # 🚨 [긴급 패치] 3-way 데이터 안전 로드 및 그룹별 평균(mean_Base, mean_Mid, mean_Target) 명시적 할당
  if(!exists("expr_3way") || !exists("meta_3way")) {
    expr_3way <- readRDS(file.path(data_dir, "Combined_Expr_3WAY_FULL.rds"))
    meta_3way <- readRDS(file.path(data_dir, "Combined_Meta_3WAY.rds"))
    if(!"Sample" %in% colnames(meta_3way)) meta_3way <- meta_3way %>% tibble::rownames_to_column("Sample")
    meta_3way$Sample <- gsub("\\.", "-", meta_3way$Sample)
    colnames(expr_3way) <- gsub("\\.", "-", colnames(expr_3way))
    common_3way <- intersect(meta_3way$Sample, colnames(expr_3way))
    meta_3way <- meta_3way %>% filter(Sample %in% common_3way) %>% arrange(match(Sample, common_3way))
    expr_3way <- expr_3way[, meta_3way$Sample, drop=FALSE]
  }
  
  mean_Base   <- rowMeans(expr_3way[, meta_3way$Group == "Normal", drop = FALSE], na.rm = TRUE)
  mean_Mid    <- rowMeans(expr_3way[, meta_3way$Group == "Primary", drop = FALSE], na.rm = TRUE)
  mean_Target <- rowMeans(expr_3way[, meta_3way$Group == "Recurrence", drop = FALSE], na.rm = TRUE)
  
  message("-> [Step 3] Mining Non-Monotonic patterns based on Universal parameters...")
  full_meta <- deg_res %>%
    inner_join(cox_df, by="Gene") %>%
    mutate(
      # Step 2에서 정의한 변수명(mean_Base, mean_Mid, mean_Target)을 정확히 매핑
      Mean_Base = mean_Base[Gene], 
      Mean_Mid = mean_Mid[Gene], 
      Mean_Target = mean_Target[Gene],
      
      # N=Normal(Base), P=Primary(Mid), R=Recurrence(Target)
      # ① 계단식 상승 (N < P < R)
      Is_Stair_Up = (Mean_Mid > Mean_Base + 0.3) & (Mean_Target > Mean_Mid + 0.3),
      # ② 계단식 하강 (N > P > R)
      Is_Stair_Down = (Mean_Mid < Mean_Base - 0.3) & (Mean_Target < Mean_Mid - 0.3),
      # ③ 정체 후 상승 (N ≒ P < R)
      Is_Stagnant_Up = (abs(Mean_Mid - Mean_Base) <= 0.3) & (Mean_Target > Mean_Mid + 0.3),
      # ④ 정체 후 하강 (N ≒ P > R)
      Is_Stagnant_Down = (abs(Mean_Mid - Mean_Base) <= 0.3) & (Mean_Target < Mean_Mid - 0.3),
      # ⑤ 피크형 (N < P > R)
      Is_Peaking = (Mean_Mid > Mean_Base + 0.3) & (Mean_Mid > Mean_Target + 0.3),
      # ⑥ 바닥형 (N > P < R)
      Is_Bottoming = (Mean_Mid < Mean_Base - 0.3) & (Mean_Mid < Mean_Target - 0.3)
    )
  
  write_xlsx(full_meta, file.path(out_root, "00_Complete_6_Trajectory_Patterns_Summary.xlsx"))
  
  # 7. 카테고리별 시각화 대상 선정 및 루프 플로팅
  categories <- list(
    "Type_1_Stair_Up"      = full_meta %>% filter(Is_Stair_Up == TRUE) %>% arrange(P_Val),
    "Type_2_Stair_Down"    = full_meta %>% filter(Is_Stair_Down == TRUE) %>% arrange(P_Val),
    "Type_3_Stagnant_Up"   = full_meta %>% filter(Is_Stagnant_Up == TRUE) %>% arrange(P_Val),
    "Type_4_Stagnant_Down" = full_meta %>% filter(Is_Stagnant_Down == TRUE) %>% arrange(P_Val),
    "Type_5_Peaking"       = full_meta %>% filter(Is_Peaking == TRUE) %>% arrange(P_Val),
    "Type_6_Bottoming"     = full_meta %>% filter(Is_Bottoming == TRUE) %>% arrange(P_Val)
  )
  
  color_3way <- c("Normal" = "#377EB8", "Primary" = "#4DAF4A", "Recurrence" = "#E41A1C")
  my_comparisons <- list(c("Normal", "Primary"), c("Primary", "Recurrence"), c("Normal", "Recurrence"))
  
  for(cat_name in names(categories)) {
    cat_df <- categories[[cat_name]]
    if(nrow(cat_df) == 0) next
    
    cat_dir <- file.path(out_root, cat_name)
    dir.create(cat_dir, showWarnings = FALSE, recursive = TRUE)
    
    target_genes <- head(cat_df$Gene, 5) # 카테고리당 가장 대표적인 5개 유전자 선정
    message(sprintf("   ▶ Plotting Category [ %s ]: Found %d genes, plotting top %d...", 
                    cat_name, nrow(cat_df), length(target_genes)))
    
    for(i in seq_along(target_genes)) {
      gene <- target_genes[i]
      rank_prefix <- sprintf("%02d", i)
      
      try({
        # [A] 3-Way Boxplot
        df_plot <- data.frame(Sample = colnames(expr_3way), Expr = as.numeric(expr_3way[gene, ])) %>%
          left_join(meta_3way %>% dplyr::select(Sample, Group), by="Sample") %>%
          filter(Group %in% c("Normal", "Primary", "Recurrence")) %>%
          mutate(Group = factor(Group, levels = c("Normal", "Primary", "Recurrence")))
        
        p_box <- ggplot(df_plot, aes(x = Group, y = Expr, fill = Group)) +
          geom_violin(trim = FALSE, alpha = 0.4, color = NA) + 
          geom_boxplot(width = 0.2, outlier.shape = NA, color = "black", alpha = 0.8) + 
          geom_jitter(width = 0.1, size = 1, alpha = 0.2) + 
          scale_fill_manual(values = color_3way) + 
          stat_compare_means(comparisons = my_comparisons, method = "t.test", label = "p.signif") + 
          theme_bw(base_size = 12) + 
          labs(title = paste0("Trajectory: ", gene), x = "", y = "Log2 Expression") + 
          theme(legend.position = "none", plot.title = element_text(face="bold"))
        
        # [B] Primary KM Survival
        df_pri <- df_plot %>% 
          left_join(meta_3way %>% dplyr::select(Sample, OS_Time, OS_Status), by="Sample") %>%
          filter(Group == "Recurrence", !is.na(OS_Time), OS_Time > 0, !is.na(OS_Status))
        
        if(nrow(df_pri) > 10) {
          cut_pri <- median(df_pri$Expr, na.rm=TRUE)
          
          # 라벨링 설정
          label_high <- ifelse(cat_name == "Type_C_Compensatory", "High Expression (Sustained Defense)", "High Expression")
          label_low  <- ifelse(cat_name == "Type_C_Compensatory", "Low Expression (Failed Defense)", "Low Expression")
          
          df_pri$Strata <- factor(ifelse(df_pri$Expr > cut_pri, label_high, label_low), 
                                  levels=c(label_low, label_high))
          
          fit_pri <- survfit(Surv(OS_Time, OS_Status) ~ Strata, data=df_pri)
          p_km <- ggsurvplot(fit_pri, data=df_pri, pval=TRUE, 
                             palette=c("#377EB8", "#E41A1C"), 
                             title=paste0(gene, " Survival in Recurrence"),
                             legend.labs=c(label_low, label_high),
                             legend.title="",
                             ggtheme=theme_bw(base_size = 11), risk.table=FALSE)$plot
        } else {
          p_km <- ggplot() + theme_void() + ggtitle("Recurrence OS N/A")
        }
        
        # [C] 결합 및 저장
        combined_plot <- ggarrange(p_box, p_km, ncol=2, labels=c("A", "B"), widths=c(1, 1.2))
        final_annotated_plot <- annotate_figure(
          combined_plot,
          top = text_grob(sprintf("Non-Monotonic / Evolutionary Pathway: %s\n(Category: %s)", gene, gsub("Type_._", "", cat_name)), 
                          color = "black", face = "bold", size = 14)
        )
        
        ggsave(file.path(cat_dir, paste0(rank_prefix, "_Combined_Plot_", gene, ".jpg")), 
               final_annotated_plot, width=11, height=5.5, dpi=300)
        ggsave(file.path(cat_dir, paste0(rank_prefix, "_Combined_Plot_", gene, ".pdf")), 
               final_annotated_plot, width=11, height=5.5)
        
      }, silent = TRUE)
    }
  }
}

message("--- 🛡️ [Script 11.6] Completed. Check '8_Non_Monotonic_Exploratory_Plots' folder. ---")