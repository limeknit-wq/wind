-- =============================================
-- Author:		<kim,inchul>
-- Create date: <2015.07.17>
-- Description:	<수납정보 테이블의 납입월도,납입일자,납입회차 를  계약마스터에 max 것을 최종 반영하기...>
-- exec P_ContractUpload_수금업로드_월도비매칭_건별반영 'A', 'ISR108','1205948410011','admin'
-- =============================================
CREATE PROCEDURE [dbo].[P_ContractUpload_수금업로드_월도비매칭_건별반영]
   @구분          varchar(1) ,  -- A:월도비매칭건, B:실효건->정상처리   
   @보험사코드    varchar(10),
   @증권번호      varchar(50),
   @작업사원코드  varchar(10) =''
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	 
    if (isnull(@보험사코드,'') ='' or isnull(@증권번호,'') ='') begin

	    Raiserror('   보험사코드나 증권번호가 없습니다....',16, 1, '', '', '')
		return -1
	end

	if @구분 = 'A' begin	 -- 최종월도 미매칭건 처리 

	-- 1. 수납자료 가져와서 최종납입월도에 따라 상태변경.
	  -- drop table #tmp
	  select distinct 보험사코드, 증권번호, 최종월도, 최종입금일, 납입회차 
		  into #tmp
		 from 계약_수금마스터(nolock) 
		where 보험사코드 = @보험사코드
		  and 증권번호   = @증권번호

	   CREATE NONCLUSTERED INDEX [tmp_idx_#tmp_001] ON #tmp ( 보험사코드 ASC,증권번호 asc )

	  -- drop table #tmp_rst
	  select  a.* into #tmp_rst
		 from #tmp a 
		where a.최종월도 = ( select max(최종월도) from #tmp where 보험사코드 = a.보험사코드 and 증권번호 = a.증권번호)
  
	  CREATE NONCLUSTERED INDEX [tmp_idx_#tmp_rst] ON #tmp_rst ( 보험사코드 ASC,증권번호 asc )
   
	   -- 검증
	   -- select 보험사, 증권번호, 납입월도,count(*) from #tmp_rst group by 보험사, 증권번호, 납입월도 having count(*) > 1
	   -- 중복된것 중에서, 납입회차가 큰것만 남긴다.
	   delete TBL from (
		SELECT 
		  ROW_NUMBER() OVER (PARTITION BY 보험사코드, 증권번호, 최종월도 
		  ORDER BY 납입회차 desc) AS ROWNUM 
			from #tmp_rst 
	   ) as TBL where tbl.ROWNUM > 1
     

		-- 최종반영...계약에 업데이트.
		update b set 최종납입회차 = a.납입회차,
					 최종납입월도 = a.최종월도, 
					 최종납입일   = a.최종입금일,
					 수정사원코드  = @작업사원코드,
					 수정일자      = getdate() 
		 from #tmp_rst a
		  inner join 계약마스터 b on a.보험사코드 = b.보험사코드 and a.증권번호 = b.증권번호 
		  --and a.납입월도 > b.최종납입월도
		  and a.최종월도 <> ''
		  and isnull(a.납입회차,'') not in (0, '')
  end
  
if @구분 = 'B' begin   -- 실효건,,, 정상으로 처리ㅣㅣ
     
	 declare @일련번호 bigint = 0,
	         @시작일자 varchar(8) = convert(varchar(8), getdate(),112) ;

	 select  @일련번호 = isnull(max(일련번호),0) 
	  from 계약상태이력 a 
	  where 보험사코드 =  @보험사코드 
	    and 증권번호   =  @증권번호
	    and 종료일자 = 
	        (select max(종료일자) from 계약상태이력 where 보험사코드 = a.보험사코드 and a.증권번호 = 증권번호 ) 

      -- select * from 계약상태이력 where 증권번호 ='L01304400635'

	  if (@일련번호 = 0) begin
	    -- 신규등록
	  
		      insert into 계약상태이력(보험사코드,증권번호,시작일자,종료일자,회차,계약상태,계약상세상태,납입보험료, 보험사환산P_1차년도,변경구분,비고,등록사원코드,등록일자) 
			  select @보험사코드 , a.증권번호 ,a.계약일자,'99991231' 종료일자,a.최종납입회차, 'C01' as 계약상태, '01' 계약상세상태 
				    ,a.원보험료,0,'실효건_수금자료로정상처리',a.비고,'admin',getdate()
				from 계약마스터 a
			  where a.보험사코드 =  @보험사코드 
			    and a.증권번호   =  @증권번호  --'105105856'

			update a set 계약상태 ='C01', 계약상세상태 ='01' , 상태변경일자 = @시작일자
			  from 계약마스터 a 
			 where 보험사코드 = @보험사코드 
			   and 증권번호   = @증권번호 
			    
      end
	  else begin 

	         update a set 종료일자 = convert(varchar(8), dateadd(d,-1,@시작일자),112)
			   from 계약상태이력 a  
			  where 일련번호   = @일련번호
			    and 보험사코드 = @보험사코드 
				and 증권번호   = @증권번호 
	         
	         insert into 계약상태이력(보험사코드,증권번호,시작일자,종료일자,회차,계약상태,계약상세상태,납입보험료, 보험사환산P_1차년도,변경구분,비고,등록사원코드,등록일자) 
			 select a.보험사코드 , a.증권번호 , @시작일자 ,'99991231' 종료일자,a.최종납입회차, 'C01' as 계약상태, '01' 계약상세상태 
				   ,a.원보험료,0,'실효건_수금자료로정상처리',a.비고,'admin',getdate()
			   from 계약마스터 a
			  where a.보험사코드 = @보험사코드 
			  and a.증권번호     = @증권번호

			update a set 계약상태 ='C01', 계약상세상태 ='01' , 상태변경일자 = @시작일자
			  from 계약마스터 a 
			 where 보험사코드 = @보험사코드 
			   and 증권번호   = @증권번호  

	  end 

 end
   
END
 