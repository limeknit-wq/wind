-- =============================================
-- Author:		IC,Kim
-- Create date: 2019.12.23
-- Description:	계약 <> 수금자료 최종 월도 미매칭건...

-- select * from 계약_수금업로드 where 작업일자 like '201603%'
-- delete from 계약_수금업로드 where 작업일자 like '201603%'
-- =============================================
CREATE PROCEDURE [dbo].[P_ContractUpload_수금업로드_최종월도비매칭](
	 @구분				VARCHAR(2)		= 's' 
	,@보험사코드		VARCHAR(15)		= '' 
	,@작업사원코드      varchar(10)     = ''
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	

-- 1. 수납자료 가져와서 최종납입월도에 따라 상태변경.
  -- drop table #tmp
  select distinct 보험사코드, 증권번호, 최종월도, 최종입금일, 납입회차
     into #tmp 
     from 계약_수금마스터(nolock) 
	where 보험사코드 =   @보험사코드
  CREATE NONCLUSTERED INDEX [tmp_idx_#tmp] ON #tmp ( 보험사코드 ASC,증권번호 asc )

 -- select 보험사코드,count(*)   delete from #tmp where 보험사코드 <> 'ISR111'

  -- drop table #tmp_rst
  select  a.* 
      into #tmp_rst
     from #tmp a 
    where a.최종월도 = ( select max(최종월도) from #tmp where 보험사코드 = a.보험사코드 and 증권번호 = a.증권번호)
  
  CREATE NONCLUSTERED INDEX [tmp_idx_#tmp_rst] ON #tmp_rst ( 보험사코드 ASC,증권번호 asc )
   
   -- 검증
   -- select 보험사, 증권번호, 납입월도,count(*) from #tmp_rst group by 보험사, 증권번호, 납입월도 having count(*) > 1
   -- 중복된것 중에서, 납입회차가 큰것만 남긴다.
   delete TBL  -- select *
   from (
    SELECT 
      ROW_NUMBER() OVER (PARTITION BY 보험사코드, 증권번호, 최종월도 
      ORDER BY 납입회차 desc) AS ROWNUM 
        from #tmp_rst 
   ) as TBL where tbl.ROWNUM > 1
    

   -- 납입회차 셋팅
   --update a set 납입회차 = b.납입회차 
   --  from #tmp_rst a, 수납정보 b  
   -- where a.보험사 = b.보험사 and a.증권번호 = b.증권번호 and a.납입월도 = b.납입월도

   -- 검증 -----------------------------------------------------------------------------------------
   if @구분 = 's'   -- 최종월도 안맞는거 셋팅

	   select a.증권번호,a.최종월도 as 수금_납입월도,a.최종입금일 as 수금_납입일자,a.납입회차 as 수금_납입회차,
			  b.최종납입월도 as 계약_납입월도,b.최종납입일 as 계약_납입일자,b.최종납입회차 as 계약_납입회차,'0' CHK,
			  a.보험사코드
		 from #tmp_rst a
		  inner join 계약마스터 b(nolock) on  a.보험사코드 = b.보험사코드 
											  and a.증권번호 = b.증권번호 
		 where a.최종월도 <> b.최종납입월도 
		   and a.최종월도 <> ''
		   and isnull(a.납입회차,'') not in (0, '')
		  order by a.증권번호

   else if @구분 = 's2'  -- 계약상태가 C07-실효 인데, 수금은 정상으로 즉, 연체까지인경우.
   begin
         select a.증권번호,b.계약상태, a.최종월도 as 수금_납입월도,a.최종입금일 as 수금_납입일자,a.납입회차 as 수금_납입회차,
			  b.최종납입월도 as 계약_납입월도,b.최종납입일 as 계약_납입일자,b.최종납입회차 as 계약_납입회차,'0' CHK,
			  a.보험사코드
		 from #tmp_rst a
		  inner join 계약마스터 b(nolock) on  a.보험사코드 = b.보험사코드 
											  and a.증권번호 = b.증권번호 
											  and b.계약상태 ='C07'  -- 실효...
		 where a.최종월도 >= convert(varchar(6), dateadd(m,-1,getdate()),112)  -- 전월까지 최종입금이 들어온건,,, 계약상태를 변경해줘야한다,..C01-001 로 
		   and a.최종월도 <> ''
		   and isnull(a.납입회차,'') not in (0, '')
		  order by a.증권번호
   end

   else begin -- 반영........

		-- 최종반영...계약에 업데이트.
		update b set 최종납입회차 = a.납입회차
					,최종납입월도 = a.최종월도
					,최종납입일   = a.최종입금일 
		 from #tmp_rst a, 계약마스터 b 
		where a.보험사코드 = b.보험사코드
		  and a.증권번호 = b.증권번호 
		  --and a.납입월도 > b.최종납입월도
		  and a.최종월도 <> ''
		  and isnull(a.납입회차,'') not in (0, '')

		select a.증권번호,a.최종월도 as 수금_납입월도,a.최종입금일 as 수금_납입일자,a.납입회차 as 수금_납입회차,
			   b.최종납입월도 as 계약_납입월도,b.최종납입일 as 계약_납입일자,b.최종납입회차 as 계약_납입회차,'0' CHK,
			   a.보험사코드
		 from #tmp_rst a, 계약마스터 b(nolock) 
		where a.보험사코드 = b.보험사코드 and a.증권번호 = b.증권번호 
		  and a.최종월도 <> b.최종납입월도
		  and a.최종월도 <> ''
		  and isnull(a.납입회차,'') not in (0, '')
		  order by a.증권번호

   end

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END


