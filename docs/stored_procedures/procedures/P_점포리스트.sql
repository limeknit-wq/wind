-- =============================================
-- Author:		 
-- Create date: 2022.02.03 
 

-- EXEC P_점포리스트  '0000000000' , 'Y'
-- =============================================
CREATE PROCEDURE [dbo].[P_점포리스트]  
  @점포코드		AS NVARCHAR(10) = '',
  --@기준년월		AS NVARCHAR(6)  = '',
  @폐쇄조직포함  varchar(1) = ''
AS
BEGIN
	 
	SET NOCOUNT ON; 
	  
	 
	 if isnull(@폐쇄조직포함,'') = 'Y'
	   select a.* , case when 점포레벨 not in ('0','1','2') then (점포레벨 -1) else 점포레벨 end as 점포레벨_new,
	          CONVERT(VARCHAR(30), a.등록일자,120) as 등록일자_new,
			  CONVERT(VARCHAR(30), a.수정일자,120) as 수정일자_new	         
		    from 점포마스터v  a(nolock)
			 inner join F_ORG_TopDown_과거시점조직연동(@점포코드,convert(varchar(6),getdate(),112)) b on a.직상점포코드 = b.점포코드
		  where a.점포코드 <> '0000000000' 
		  order by 순서3
   else
	  select a.* , case when 점포레벨 not in ('0','1','2') then (점포레벨 -1) else 점포레벨 end as 점포레벨_new,
	          CONVERT(VARCHAR(30), a.등록일자,120) as 등록일자_new,
			  CONVERT(VARCHAR(30), a.수정일자,120) as 수정일자_new	         
		    from 점포마스터v  a(nolock)
			 inner join F_ORG_TopDown_현시점(@점포코드) b on a.직상점포코드 = b.점포코드 and b.사용여부 = 'T' 
		  where a.점포코드 <> '0000000000'
		    and a.폐쇄일자 = '99991231'
		 order by a.순서3
	 

END
 


 --select * from F_ORG_TopDown_과거시점조직연동('0000000000','202202')
 --order by 순서3
