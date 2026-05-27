# module-9-system — SP 인덱스

총 68개 SP

## 참조 테이블 (104개)

- AA
- BB
- BO_BOARD_
- BO_BOARD_00001
- BO_BOARD_00002
- BO_BOARD_00003
- BO_BOARD_00004
- BO_BOARD_00005
- BO_BOARD_00009
- BO_BOARD_00011
- BO_BOARD_00013
- BO_BOARD_00022
- BO_BOARD_00023
- BO_BOARD_00038
- BO_BOARD_00041
- BO_BOARD_ADMIN
- BO_BOARD_FILE
- BO_BOARD_FIlE
- BO_BOARD_HIS
- BO_BOARD_IS_READ
- BO_BOARD_MENU
- BO_BOARD_is_read
- BO_REPLY_COMMENT
- CASCADE
- FN_SPLIT
- F_MENU_TopDown
- F_ORG_TopDown
- F_ORG_TopDown_현시점
- F_Promotion_MMC_조회
- F_재적기준
- GaSysII
- GaSys_BBS
- HU_PERSON_MST
- IS_ACCCOMPANY
- KGA_ONL
- MEGA2014_BBS
- MESSAGE_RECEIVE
- MESSAGE_SEND
- OG_DEPT_MST
- Promotion_MMC_Point기준
- Promotion_MMC_Racing
- SDK_SMS_SEND
- SY_DashBoard_일일집계_FP
- SY_DashBoard_일일집계_본부지점
- SY_DashBoard_일일집계_유지율
- SY_DashBoard_일일집계_유지율_지점
- SY_DashBoard_일일집계_회사본부
- SY_DashBoard_직책별월별재직
- SY_GROUP_MNU
- SY_HRCODE
- SY_JOB_이력관리
- SY_LOGIN_ACCEPT_IP
- SY_LOGIN_ACCESS_LOG
- SY_LOGIN_PASS_CHANGE_LOG
- SY_MENU_ACCESS_LOG
- SY_MENU_MST
- SY_POPUP
- SY_SYSUSER
- SY_USER_MNU
- SY_권한관리
- SY_대량작업이력
- SY_멀티권한V
- SY_멀티조직권한관리V
- SY_본부스텝정보
- SY_일정관리
- SY_점포KPI
- SY_출석관리
- SY_테이블스펙
- SY_프로그램버전관리
- TEST_DATA
- bo_board_00003
- fk_columns
- gasys
- index_column
- kga_onl
- mega2014_bbs
- sy_테이블스펙
- sys
- syscolumns
- syscomments
- sysconstraints
- sysforeignkeys
- sysindexes
- sysindexkeys
- sysobjects
- sysproperties
- tmp_BO_BOARD_MOVE
- tmp_유지율_6개월
- tmp_점포목표
- 계약_유지율_보험사항목별
- 계약마스터
- 사원_비밀번호재발급
- 사원_상세2
- 사원_시험마스터
- 사원_시험접수
- 사원_해촉자관리
- 사원마스터
- 사원마스터V
- 사원마스터v
- 사원점포변경이력
- 수수료공유자
- 신계약마스터
- 점포마스터
- 처리

## SP 목록

| SP Name | Lines | Referenced Tables |
|---------|-------|-------------------|
| BO_BOARD_등록 | 141 | BO_BOARD_00022 |
| BO_REPLY_COMMENT_등록 | 128 | BO_BOARD_00004, BO_BOARD_00009, BO_REPLY_COMMENT |
| MESSAGE_SEND_RECEIVE | 29 | KGA_ONL, MESSAGE_RECEIVE, MESSAGE_SEND, 사원마스터 |
| P_AuthGroupMenuList_권한별메뉴 | 152 | SY_GROUP_MNU, SY_MENU_MST |
| P_AuthGroupMenuList_그룹권한복사삭제 | 63 | SY_GROUP_MNU |
| P_AuthMenuMasterE_메뉴조회 | 24 | BO_BOARD_MENU, SY_MENU_MST |
| P_AuthMenuUserList_메뉴별사용자 | 57 | F_ORG_TopDown_현시점, SY_MENU_MST, SY_USER_MNU, 사원마스터v |
| P_BO_BOARD_ADMIN_수정삭제 | 157 | BO_BOARD_ADMIN |
| P_BO_BOARD_FILE_등록 | 41 | BO_BOARD_FILE |
| P_BO_BOARD_FILE_조회 | 35 | mega2014_bbs |
| P_BO_BOARD_MAKE | 162 | BO_BOARD_00002, BO_BOARD_ADMIN, sysobjects |
| P_BO_BOARD_MOVE | 191 | AA, BB, BO_BOARD_, BO_BOARD_00001, BO_BOARD_00023 외 4개 |
| P_BO_BOARD_MOVE_test | 186 | AA, BB, BO_BOARD_, BO_BOARD_FILE, BO_BOARD_FIlE 외 1개 |
| P_BO_BoardList_읽기등록 | 54 | BO_BOARD_IS_READ |
| P_BO_FileList | 35 | mega2014_bbs |
| P_BoBoard_List_리스트조회 | 101 | BO_BOARD_00011, BO_BOARD_ADMIN, BO_BOARD_FILE, BO_BOARD_HIS, BO_REPLY_COMMENT |
| P_Bo_BoardModfiy_fm_글등록 | 136 | BO_BOARD_00003, BO_BOARD_00038, bo_board_00003 |
| P_Bo_BoardModfiy_fm_글수정 | 96 | TEST_DATA, bo_board_00003 |
| P_Bo_BoardModfiy_jisa_글등록 | 167 | BO_BOARD_00003, BO_BOARD_00011, bo_board_00003, 사원마스터 |
| P_Bo_BoardModfiy_jisa_글수정 | 121 | BO_BOARD_00011, TEST_DATA, bo_board_00003 |
| P_Bo_BoardModfiy_글등록 | 260 | BO_BOARD_00001, BO_BOARD_00003, BO_BOARD_00011, BO_BOARD_00041, bo_board_00003 외 1개 |
| P_Bo_BoardModfiy_글등록_DSC | 144 | BO_BOARD_00003, bo_board_00003 |
| P_Bo_BoardModfiy_글수정 | 138 | BO_BOARD_00011, TEST_DATA, bo_board_00003 |
| P_Bo_BoardModfiy_글수정_DSC | 81 | bo_board_00003 |
| P_Bo_BoardModify_jisa_글삭제 | 24 | BO_BOARD_00003 |
| P_Bo_BoardModify_글삭제 | 24 | BO_BOARD_00003 |
| P_Bo_BoardModify_파일첨부 | 31 | BO_BOARD_FILE |
| P_Bo_BoardModify_파일첨부_삭제 | 17 | BO_BOARD_FILE |
| P_BoardModify_p03_조직선택 | 41 | F_ORG_TopDown_현시점, 사원마스터v |
| P_BoardModify_p03_지사이하레벨 | 30 | F_ORG_TopDown_현시점 |
| P_ChangePassword_p01_비밀번호 | 117 | SY_LOGIN_PASS_CHANGE_LOG, SY_SYSUSER, 사원마스터v |
| P_ExamBoardRequest_시험마스터_저장 | 59 | 사원_시험마스터 |
| P_ExamBoardRequest_시험마스터_조회 | 33 | 사원_시험마스터 |
| P_ExamBoardRequest_시험접수_저장 | 151 | 사원_시험접수, 사원마스터v |
| P_ExamBoardRequest_시험접수_접수상태_저장 | 24 | 사원_시험접수 |
| P_ExamBoardRequest_시험접수_조회 | 42 | F_ORG_TopDown, SY_HRCODE, 사원_시험접수, 사원마스터 |
| P_HOMEP_게시판 | 167 | gasys |
| P_MainPopupOpen_메인팝업오픈 | 61 | SY_POPUP |
| P_Mobile_qna게시판 | 162 | BO_BOARD_00005, BO_BOARD_ADMIN, BO_BOARD_FILE, 사원마스터v |
| P_Mobile_게시판 | 314 | BO_BOARD_00005, BO_BOARD_00013, BO_BOARD_ADMIN, BO_BOARD_FILE, BO_BOARD_is_read 외 4개 |
| P_PopupManagePgm_팝업관리_저장 | 136 | SY_POPUP |
| P_PopupManagePgm_팝업관리_조회 | 77 | GaSys_BBS, SY_MENU_MST, SY_POPUP, mega2014_bbs |
| P_SY_AuthGroupMenuList_Save01 | 178 | SY_GROUP_MNU |
| P_SY_BoardHisSave | 52 | BO_BOARD_HIS |
| P_SY_BranchRelationMapping_저장 | 100 | 점포마스터 |
| P_SY_BranchRelationMapping_조회 | 45 | SY_HRCODE, 점포마스터 |
| P_SY_DashBoard_일일집계 | 2008 | F_Promotion_MMC_조회, F_재적기준, Promotion_MMC_Point기준, Promotion_MMC_Racing, SY_DashBoard_일일집계_FP 외 17개 |
| P_SY_DashBoard_조회 | 490 | F_Promotion_MMC_조회, F_재적기준, SY_DashBoard_일일집계_FP, SY_DashBoard_일일집계_본부지점, SY_DashBoard_일일집계_유지율 외 8개 |
| P_SY_JOB_이력관리 | 18 | SY_JOB_이력관리 |
| P_SY_MENU_ACCESS_메뉴접속로그 | 57 | SY_MENU_ACCESS_LOG, SY_프로그램버전관리 |
| P_SY_MySchedule_Admin_출석현황관리_출석일 | 65 | F_ORG_TopDown_현시점, GaSysII, SY_출석관리, 사원마스터v |
| P_SY_frameLogin | 341 | SY_LOGIN_ACCEPT_IP, SY_LOGIN_ACCESS_LOG, SY_SYSUSER, SY_멀티권한V, SY_프로그램버전관리 외 4개 |
| P_SY_frameLogin_GNX | 115 | SY_LOGIN_ACCESS_LOG, SY_SYSUSER, 사원마스터, 사원마스터V |
| P_SY_frameLogin_test | 211 | HU_PERSON_MST, IS_ACCCOMPANY, OG_DEPT_MST, SY_LOGIN_ACCEPT_IP, SY_LOGIN_ACCESS_LOG 외 5개 |
| P_SY_frameLogin_로그인실패카운트_저장 | 77 | SY_SYSUSER, 처리 |
| P_SY_대량작업이력_제어 | 47 | SY_대량작업이력, 점포마스터 |
| P_SY_대량작업이력생성 | 56 | SY_대량작업이력 |
| P_SY_대량작업이력조회 | 19 | SY_대량작업이력, 사원마스터v |
| P_SY_메뉴리스트 | 193 | F_MENU_TopDown, SY_GROUP_MNU, SY_MENU_MST, SY_SYSUSER, SY_USER_MNU 외 1개 |
| P_SY_메뉴사용자검색 | 105 | F_MENU_TopDown, F_ORG_TopDown, SY_GROUP_MNU, SY_MENU_MST, SY_USER_MNU 외 2개 |
| P_SY_메뉴사용자검색_등록관리 | 281 | SY_USER_MNU |
| P_SY_문자발송처리 | 61 | SDK_SMS_SEND, 사원_비밀번호재발급 |
| P_SY_본부스텝정보조회 | 15 | SY_본부스텝정보 |
| P_SY_일정관리 | 184 | SY_일정관리 |
| P_SY_일정관리_메인페이지 | 48 | SY_일정관리 |
| P_SY_테이블스펙_엑셀자료생성 | 540 | SY_HRCODE, SY_테이블스펙, sy_테이블스펙, sys, syscolumns 외 7개 |
| P_SY_테이블스펙_엑셀자료생성_KIC | 520 | SY_테이블스펙, sy_테이블스펙, sys, syscolumns, syscomments 외 6개 |
| P_SY_테이블스펙_쿼리생성 | 174 | CASCADE, fk_columns, index_column, sy_테이블스펙, sys |
