




 
 /*
 시점별로 (시점 조건을 넣어서) 모집/성과/계약관리 K율 검색할수 있는 View
   
 select * from FAV5_PAYRATE_TABLE_F01V
  where  점포코드 in ('0000000017')
    and  convert(varchar(6),getdate(),112) between 시작년월 and 종료년월
 */
 CREATE VIEW [dbo].[FAV5_DEFAULT_PAYTYPEV] as



select a.ACCYYMM 시작년월
,		isnull((select min(convert(float,LEFT(CONVERT(NVARCHAR, DATEADD(DD,   -1, ACCYYMM + '01'), 112),6)))  
                 from FAV5_DEFAULT_PAYTYPE 
                where CD_DEPT = a.CD_DEPT
				  and BOJONG_CODE = a.BOJONG_CODE
				  and ISRCORPCD = a.ISRCORPCD
                  and convert(int,ACCYYMM) > convert(int,a.ACCYYMM)),'999912') as 종료년월 
		
,		a.CD_DEPT
,		a.ISRCORPCD	
,		a.BOJONG_CODE
,		a.본부코드
,		a.지사코드
,		a.지점코드
,		a.CD_PAYTYPE
,		a.CD_DIVTYPE
,		a.NO_REGIST		
,		a.DT_REGIST		
,		a.NO_MODIFY		
,		a.DT_MODIFY		
from FAV5_DEFAULT_PAYTYPE a (nolock)
  
-- 



