

-- =============================================
-- Author:		S.H.J
-- Create date: 2016.07.04
-- Description:	본부별 업무추진비 - 송금파일 생성

-- exec [P_BusinessTaskForceCostPgm_본부별업무추진비_송금파일] '0','S2','0000000001','201507','201607'
-- select * from 점포_본부별업무추진비
-- =============================================
CREATE PROCEDURE [dbo].[P_BusinessTaskForceCostPgm_본부별업무추진비_송금파일] 
  @점포코드		AS NVARCHAR(10) 
, @업적년월		AS NVARCHAR(6)
as
  set nocount on;


--송금파일용 


			select 은행                as 은행명, 
			       계좌                as 계좌번호,
				   업무추진비_송금액   as 송금,
				   예금주+'업무추진비' as 송금계좌표시,
				   '업무추진비'     as 입금계좌표시,
				   점포명              as 지사

			  FROM 점포_본부별업무추진비 A
				   INNER JOIN F_ORG_TopDown('0000000001') B ON A.점포코드 = B.점포코드

				WHERE	A.업적년월 = @업적년월
				  and  업무추진비_송금액 > 0 


