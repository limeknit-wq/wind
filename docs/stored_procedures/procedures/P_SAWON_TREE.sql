/********************************************************************************
* PROCEDURE Name:  P_SAWON_TREE
* author        :  IC,KIM
* version       :  1.0
* Created       :  2016.01.19
* Modify        :  
* Overview      :  사원트리 구조.
* INPUT         :  
* USED          :  
* Ex)           :  
* COMMENTS		:
*******************************************************************************/
 CREATE proc [dbo].[P_SAWON_TREE]
  @CD_DEPT  varchar(10) = ''
  as
  set nocount on
   

 begin
 select lvl,CD_DEPT,NM_DEPT,NO_EMP,NM_KORNAME
  from ( -- 조직트리
		 select lvl,CD_DEPT,NM_DEPT,'' NO_EMP,'' NM_KORNAME , --'' NM_CODE,
				CD_DEPT00,CD_DEPT01,CD_DEPT02,CD_DEPT03,CD_DEPT04,
				CD_DEPT05,CD_DEPT06,CD_DEPT07,CD_DEPT08,CD_DEPT09,CD_DEPT10
		 from F_OG_TopDown(@CD_DEPT) 
		 where CD_DEPT00 IS NOT NULL

		 UNION ALL
		 -- 사원리스트.
		 select lvl+1,a.CD_DEPT,b.NM_KORNAME+' ['+b.NM_JOBRES+'('+case when YN_RETIRE='F' then '재직' else '퇴직' end+')]',b.NO_EMP,b.NM_KORNAME, --b.NM_JOBRES,
				a.CD_DEPT00,a.CD_DEPT01,a.CD_DEPT02,a.CD_DEPT03,a.CD_DEPT04,
				a.CD_DEPT05,a.CD_DEPT06,a.CD_DEPT07,a.CD_DEPT08,a.CD_DEPT09,a.CD_DEPT10
		   from F_OG_TopDown(@CD_DEPT) a, HU_PERSON_MST_V b 
		   where a.CD_DEPT =  b.CD_DEPT
			 and a.CD_DEPT00 IS NOT NULL 
		 ) TBL 
 order by CD_DEPT00,CD_DEPT01,CD_DEPT02,CD_DEPT03,CD_DEPT04,
        CD_DEPT05,CD_DEPT06,CD_DEPT07,CD_DEPT08,CD_DEPT09,CD_DEPT10,cd_dept,lvl

end




