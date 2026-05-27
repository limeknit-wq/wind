/*
   사원별 메뉴 권한 처리...
   ic,Kim
   2018.01.15 
*/
-- P_EmpAuthPgm_02_사원별권한 'M620002','admin'

CREATE proc [dbo].[P_EmpAuthPgm_02_사원별권한]
 @사원코드  varchar(10) = '',
 @작업자    varchar(10) = ''
as
   set nocount on;

  SELECT 	    SP.CD_PROGRAM
	,			SP.NM_PROGRAM
	,			SP.NO_LEVEL
	,			SP.CD_PARENT
	,			ISNULL(AG.YN_USE, '0')		AS YN_USE
    ,			ISNULL(AG.YN_MNU, '0')		AS YN_MNU
	,			ISNULL(AG.BTN_SAVE, '0')		AS BTN_SAVE
	,			ISNULL(AG.BTN_NEW, '0')	AS BTN_NEW
	,			ISNULL(AG.BTN_DEL, '0')	AS BTN_DEL
	,			ISNULL(AG.BTN_VIEW, '0')	AS BTN_VIEW
	,			ISNULL(AG.BTN_PRT, '0')	AS BTN_PRT
	,			ISNULL(AG.BTN_EXCEL, '0')	AS BTN_EXCEL
	,			ISNULL(AG.BTN_YN_01, '0')	AS BTN_YN_01
	,			ISNULL(AG.BTN_YN_02, '0')	AS BTN_YN_02
	,			ISNULL(AG.BTN_YN_03, '0')	AS BTN_YN_03
	,			ISNULL(AG.BTN_YN_04, '0')	AS BTN_YN_04
	,			ISNULL(AG.BTN_YN_05, '0')	AS BTN_YN_05
	,			ISNULL(AG.BTN_YN_06, '0')	AS BTN_YN_06
	,			ISNULL(AG.BTN_YN_07, '0')	AS BTN_YN_07
	,			ISNULL(AG.BTN_YN_08, '0')	AS BTN_YN_08
	,			ISNULL(AG.BTN_YN_09, '0')	AS BTN_YN_09
	,			ISNULL(AG.BTN_YN_10, '0')	AS BTN_YN_10
	,			ISNULL(AG.BTN_YN_11, '0')	AS BTN_YN_11
	,			ISNULL(AG.BTN_YN_12, '0')	AS BTN_YN_12
	,			ISNULL(AG.BTN_YN_13, '0')	AS BTN_YN_13
	,			ISNULL(AG.BTN_YN_14, '0')	AS BTN_YN_14
	,			ISNULL(AG.BTN_YN_15, '0')	AS BTN_YN_15
	,			ISNULL(AG.BTN_YN_16, '0')	AS BTN_YN_16
	,			ISNULL(AG.BTN_YN_17, '0')	AS BTN_YN_17
	,			ISNULL(AG.BTN_YN_18, '0')	AS BTN_YN_18
	,			ISNULL(AG.BTN_YN_19, '0')	AS BTN_YN_19
	,			ISNULL(AG.BTN_YN_20, '0')	AS BTN_YN_20
	-- 2020.03.17 IC,Kim
			,			ISNULL(SP.BTN_NAM_01, '')	AS BTN_NAM_01
			,			ISNULL(SP.BTN_NAM_02, '')	AS BTN_NAM_02
			,			ISNULL(SP.BTN_NAM_03, '')	AS BTN_NAM_03
			,			ISNULL(SP.BTN_NAM_04, '')	AS BTN_NAM_04
			,			ISNULL(SP.BTN_NAM_05, '')	AS BTN_NAM_05
			,			ISNULL(SP.BTN_NAM_06, '')	AS BTN_NAM_06
			,			ISNULL(SP.BTN_NAM_07, '')	AS BTN_NAM_07
			,			ISNULL(SP.BTN_NAM_08, '')	AS BTN_NAM_08
			,			ISNULL(SP.BTN_NAM_09, '')	AS BTN_NAM_09
			,			ISNULL(SP.BTN_NAM_10, '')	AS BTN_NAM_10
			,			ISNULL(SP.BTN_NAM_11, '')	AS BTN_NAM_11
			,			ISNULL(SP.BTN_NAM_12, '')	AS BTN_NAM_12
			,			ISNULL(SP.BTN_NAM_13, '')	AS BTN_NAM_13
			,			ISNULL(SP.BTN_NAM_14, '')	AS BTN_NAM_14
			,			ISNULL(SP.BTN_NAM_15, '')	AS BTN_NAM_15
			,			ISNULL(SP.BTN_NAM_16, '')	AS BTN_NAM_16
			,			ISNULL(SP.BTN_NAM_17, '')	AS BTN_NAM_17
			,			ISNULL(SP.BTN_NAM_18, '')	AS BTN_NAM_18
			,			ISNULL(SP.BTN_NAM_19, '')	AS BTN_NAM_19
			,			ISNULL(SP.BTN_NAM_20, '')	AS BTN_NAM_20

			,			ISNULL(SP.BTN_YN_01, '0')	AS B_YN_01
			,			ISNULL(SP.BTN_YN_02, '0')	AS B_YN_02
			,			ISNULL(SP.BTN_YN_03, '0')	AS B_YN_03
			,			ISNULL(SP.BTN_YN_04, '0')	AS B_YN_04
			,			ISNULL(SP.BTN_YN_05, '0')	AS B_YN_05
			,			ISNULL(SP.BTN_YN_06, '0')	AS B_YN_06
			,			ISNULL(SP.BTN_YN_07, '0')	AS B_YN_07
			,			ISNULL(SP.BTN_YN_08, '0')	AS B_YN_08
			,			ISNULL(SP.BTN_YN_09, '0')	AS B_YN_09
			,			ISNULL(SP.BTN_YN_10, '0')	AS B_YN_10
			,			ISNULL(SP.BTN_YN_11, '0')	AS B_YN_11
			,			ISNULL(SP.BTN_YN_12, '0')	AS B_YN_12
			,			ISNULL(SP.BTN_YN_13, '0')	AS B_YN_13
			,			ISNULL(SP.BTN_YN_14, '0')	AS B_YN_14
			,			ISNULL(SP.BTN_YN_15, '0')	AS B_YN_15
			,			ISNULL(SP.BTN_YN_16, '0')	AS B_YN_16
			,			ISNULL(SP.BTN_YN_17, '0')	AS B_YN_17
			,			ISNULL(SP.BTN_YN_18, '0')	AS B_YN_18
			,			ISNULL(SP.BTN_YN_19, '0')	AS B_YN_19
			,			ISNULL(SP.BTN_YN_20, '0')	AS B_YN_20
			,           isnull(SP.BTN_SAVE, '0') as B_SAVE
			,           isnull(SP.BTN_NEW,  '0') as B_NEW
			,           isnull(SP.BTN_DEL,  '0') as B_DEL
			,           isnull(SP.BTN_VIEW, '0') as B_VIEW
			,           isnull(SP.BTN_PRT,  '0') as B_PRT
			,           isnull(SP.BTN_EXCEL,'0') as B_EXCEL
			, SP.NO_DISPLAY
	into #tmp_mnu

	FROM		SY_MENU_MST						SP 
				LEFT OUTER JOIN SY_USER_MNU AG	ON	SP.CD_PROGRAM = AG.CD_PROGRAM AND AG.NO_EMP = @사원코드
	WHERE		SP.YN_USE = '1' 
	ORDER BY	SP.NO_DISPLAY

	/*
			입출금관리                  : MN0701
			        	FC계좌이체      : MN070101
				        FC사업소득신고  : MN070107
				        FC원천징수      : MN070108
				        보류자관리      : MN070102
				        예외처리(지급)  : MN070104
				        예외처리(지급)항목관리 : MN070105
			급여관리	                : MN0705
			            내근급여        : MN070505
			선지급관리	                : MN0708
			            선지급등록 및 상환 : MN070801

			*/
			/*if (@작업자 not in ('admin','110105')) begin  -- 관리자, 김선영과장만 별도 메뉴관리....
			   delete from #tmp_mnu 
			    where cd_program in ('MN0701','MN070101','MN070107','MN070108','MN070102','MN070104', 'MN070105','MN0705','MN070505','MN0708','MN070801')          
			end
			*/

			select * from #tmp_mnu order by no_display