 /********************************************************************************
 * PROCEDURE Name:  P_AuthGroupMenuList_권한별메뉴
 * author        :  OH.J.S
 * version       :  1.0
 * Created       :  
 * Modify        :  2017.02.24	OH.J.S
 * Overview      :  
 * INPUT         :  
 * USED          :  
 * Ex)           :  P_AuthGroupMenuList_권한별메뉴 'x','04001'
 * COMMENTS		 :	
 *******************************************************************************/

CREATE proc [dbo].[P_AuthGroupMenuList_권한별메뉴]
@구분       varchar(1) = 's',
@권한그룹   varchar(10) ='' ,
@사원코드   varchar(10) = ''

as 
  set nocount on;
  
 
 if @구분 = 's' begin
    
		SELECT		   SP.CD_PROGRAM
			,			SP.NM_PROGRAM
			,			SP.NO_LEVEL
			,			SP.CD_PARENT
			,			ISNULL(AG.YN_USE, '0')		AS YN_USE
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
			--2017.02.24 OH.J.S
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
			, SP.NO_DISPLAY
            into        #tmp_mnu
			FROM		SY_MENU_MST						SP 
						LEFT OUTER JOIN SY_GROUP_MNU AG	ON	SP.CD_PROGRAM = AG.CD_PROGRAM AND AG.CD_AUTHORITY = @권한그룹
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
			--if (@사원코드 not in ('admin','110105')) begin  -- 관리자, 김선영과장만 별도 메뉴관리....
			--   delete from #tmp_mnu 
			--    where cd_program in ('MN0701','MN070101','MN070107','MN070108','MN070102','MN070104', 'MN070105','MN0705','MN070505','MN0708','MN070801')          
			--end

			select * from #tmp_mnu order by  NO_DISPLAY

 end
 if @구분 = 'x' begin  -- excel 용자료 받기..

          SELECT		--SP.CD_PROGRAM
						--case when sp.no_level > 1 then  replicate('.',sp.no_level*3)+SP.NM_PROGRAM else sp.NM_PROGRAM end  as NM_PROGRAM,

						case when sp.no_level = 1 then  SP.NM_PROGRAM
						     when sp.no_level = 2 then replicate('.',sp.no_level*1)+SP.NM_PROGRAM
							 when sp.no_level = 3 then replicate('.',sp.no_level*2)+SP.NM_PROGRAM
							 else  replicate('.',sp.no_level*2)+SP.NM_PROGRAM
                        end as  NM_PROGRAM

			--,			SP.NO_LEVEL
			--,			SP.CD_PARENT
			,			case when ISNULL(AG.YN_USE, '0')   ='0' then 'X' else 'O' end	AS YN_USE
			,			case when ISNULL(AG.BTN_SAVE, '0') ='0' then 'X' else 'O' end	AS BTN_SAVE
			,			case when ISNULL(AG.BTN_NEW, '0')  ='0' then 'X' else 'O' end	AS BTN_NEW
			,			case when ISNULL(AG.BTN_DEL, '0')  ='0' then 'X' else 'O' end	AS BTN_DEL
			,			case when ISNULL(AG.BTN_VIEW, '0') ='0' then 'X' else 'O' end	AS BTN_VIEW
			,			case when ISNULL(AG.BTN_PRT, '0')  ='0' then 'X' else 'O' end 	AS BTN_PRT
			,			case when ISNULL(AG.BTN_EXCEL, '0')='0' then 'X' else 'O' end	AS BTN_EXCEL
			,			case when ISNULL(AG.BTN_YN_01, '0')='0' then 'X' else 'O' end	AS BTN_YN_01
			,			case when ISNULL(AG.BTN_YN_02, '0')='0' then 'X' else 'O' end	AS BTN_YN_02
			,			case when ISNULL(AG.BTN_YN_03, '0')='0' then 'X' else 'O' end	AS BTN_YN_03
			,			case when ISNULL(AG.BTN_YN_04, '0')='0' then 'X' else 'O' end	AS BTN_YN_04
			,			case when ISNULL(AG.BTN_YN_05, '0')='0' then 'X' else 'O' end	AS BTN_YN_05
			,			case when ISNULL(AG.BTN_YN_06, '0')='0' then 'X' else 'O' end	AS BTN_YN_06
			,			case when ISNULL(AG.BTN_YN_07, '0')='0' then 'X' else 'O' end	AS BTN_YN_07
			,			case when ISNULL(AG.BTN_YN_08, '0')='0' then 'X' else 'O' end	AS BTN_YN_08
			,			case when ISNULL(AG.BTN_YN_09, '0')='0' then 'X' else 'O' end	AS BTN_YN_09
			,			case when ISNULL(AG.BTN_YN_10, '0')='0' then 'X' else 'O' end	AS BTN_YN_10
			,			case when ISNULL(AG.BTN_YN_11, '0')='0' then 'X' else 'O' end	AS BTN_YN_11
			,			case when ISNULL(AG.BTN_YN_12, '0')='0' then 'X' else 'O' end	AS BTN_YN_12
			,			case when ISNULL(AG.BTN_YN_13, '0')='0' then 'X' else 'O' end	AS BTN_YN_13
			,			case when ISNULL(AG.BTN_YN_14, '0')='0' then 'X' else 'O' end	AS BTN_YN_14
			,			case when ISNULL(AG.BTN_YN_15, '0')='0' then 'X' else 'O' end	AS BTN_YN_15
			,			case when ISNULL(AG.BTN_YN_16, '0')='0' then 'X' else 'O' end	AS BTN_YN_16
			,			case when ISNULL(AG.BTN_YN_17, '0')='0' then 'X' else 'O' end	AS BTN_YN_17
			,			case when ISNULL(AG.BTN_YN_18, '0')='0' then 'X' else 'O' end	AS BTN_YN_18
			,			case when ISNULL(AG.BTN_YN_19, '0')='0' then 'X' else 'O' end	AS BTN_YN_19
			,			case when ISNULL(AG.BTN_YN_20, '0')='0' then 'X' else 'O' end	AS BTN_YN_20
			FROM		SY_MENU_MST						SP 
						LEFT OUTER JOIN SY_GROUP_MNU AG	ON	SP.CD_PROGRAM = AG.CD_PROGRAM AND AG.CD_AUTHORITY = @권한그룹
			WHERE		SP.YN_USE = '1' 
			  --and       AG.YN_USE = '1'
			ORDER BY	SP.NO_DISPLAY

 end
