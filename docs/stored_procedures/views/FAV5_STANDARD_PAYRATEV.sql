
 
 /*
 시점별로 (시점 조건을 넣어서) 조직을 검색할수 있는 View
   
 select * from 점포마스터_시점별v 
  where  점포코드 in ('0000000031')
    and  convert(varchar(6),getdate(),112) between 시작년월 and 종료년월
 */
 CREATE VIEW [dbo].[FAV5_STANDARD_PAYRATEV] as


select a.KAPPLY_YYMM 시작년월
,		isnull((select min(convert(float,LEFT(CONVERT(NVARCHAR, DATEADD(DD,   -1, KAPPLY_YYMM + '01'), 112),6)))  
                 from FAV5_STANDARD_PAYRATE 
                where CD_DEPT = a.CD_DEPT
                  and convert(int,KAPPLY_YYMM) > convert(int,a.KAPPLY_YYMM)),'999912') as 종료년월 
,		a.SEQNO			일련번호
,		a.CD_DEPT		점포코드
,		a.S_AMOUNT		구간시작
,		a.E_AMOUNT		구간끝
,		a.OPER_FIELD1	계산식1
,		a.OPER_VALUE1	계산값1
,		a.OPER_FIELD2	계산식2
,		a.OPER_VALUE2	계산값2
,		a.NO_REGIST		등록자
,		a.DT_REGIST		등록일
,		a.NO_MODIFY		수정자
,		a.DT_MODIFY		수정일
from FAV5_STANDARD_PAYRATE a
  
-- 


















