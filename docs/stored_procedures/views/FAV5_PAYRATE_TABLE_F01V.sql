


 
 /*
 시점별로 (시점 조건을 넣어서) 모집/성과/계약관리 K율 검색할수 있는 View
   
 select * from FAV5_PAYRATE_TABLE_F01V
  where  점포코드 in ('0000000017')
    and  convert(varchar(6),getdate(),112) between 시작년월 and 종료년월
 */
 CREATE VIEW [dbo].[FAV5_PAYRATE_TABLE_F01V] as



select a.KAPPLY_YYMM 시작년월
,		isnull((select min(convert(float,LEFT(CONVERT(NVARCHAR, DATEADD(DD,   -1, KAPPLY_YYMM + '01'), 112),6)))  
                 from FAV5_PAYRATE_TABLE_F01 
                where CD_DEPT = a.CD_DEPT
                  and convert(int,KAPPLY_YYMM) > convert(int,a.KAPPLY_YYMM)),'999912') as 종료년월 
		
,		a.CD_DEPT	
,		a.CD_PAYTYPE
,		a.GB_FILTER
,		a.NM_PAYTYPE
,		a.ISRCORPCD
,		a.BOJONG_CODE
,		a.KAPPLY_YYMM
,		a.K_RATE
,		a.A_RATE
,		a.DELAY_RATE
,		a.REPAY_RATE
,		a.ISRCVT_RATE
,		a.CVT_GUBUN
,		a.YN_OVERPREMIUM
,		a.RATE01
,		a.RATE01_SUNGGA
,		a.RATE01_PREPAY
,		a.RATE02
,		a.RATE03
,		a.RATE04
,		a.RATE05
,		a.RATE06
,		a.RATE07
,		a.RATE08
,		a.RATE09
,		a.RATE10
,		a.RATE11
,		a.RATE12
,		a.RATE13
,		a.RATE14
,		a.RATE15
,		a.RATE16
,		a.RATE17
,		a.RATE18
,		a.RATE19
,		a.RATE20
,		a.RATE21
,		a.RATE22
,		a.RATE23
,		a.RATE24
,		a.RATE25
,		a.RATE26
,		a.RATE27
,		a.RATE28
,		a.RATE29
,		a.RATE30
,		a.RATE31
,		a.RATE32
,		a.RATE33
,		a.RATE34
,		a.RATE35
,		a.RATE36
,		a.NO_REGIST		
,		a.DT_REGIST		
,		a.NO_MODIFY		
,		a.DT_MODIFY		
from FAV5_PAYRATE_TABLE_F01 a (nolock)
  
-- 



