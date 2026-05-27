 /*
   수금업로드 생성건, 삭제후 초기화 처리로직
   made by kic
   2019.12.13

   select * from 계약_수금마스터 where 수금반영일자 ='20191212'

   P_ContractUpload_수금_04_초기화  5740,'20191210','ISR111','admin'
 */
CREATE PROCEDURE  [dbo].[P_ContractUpload_수금_04_초기화] (
      @수금번호     int = 0
	, @수금반영일자 varchar(8)	= ''
	, @보험사코드	varchar(10)	= '' 
	, @등록사원코드	varchar(10)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;
	

 --	1. 대상가져오기
	 
	 -- drop table #tmp_삭제대상
	 create table #tmp_삭제대상(
     보험사코드  varchar(20) null,
	 증권번호    varchar(50) null,
	 납입회차    int,
	 최종월도    varchar(6) null,

	 이전_납입회차   int,
	 이전_최종월도   varchar(6) null,
	 이전_납입일자   varchar(8) null
     )

    insert into #tmp_삭제대상(보험사코드, 증권번호, 납입회차, 최종월도)
	select 보험사코드, 증권번호, 납입회차, 최종월도 
	  from 계약_수금업로드 a(nolock)
       where 수금번호 = @수금번호 
	     and 수금반영일자 = @수금반영일자
         and 보험사코드 = @보험사코드
	
    CREATE NONCLUSTERED INDEX [tmp_idx_#tmp] ON #tmp_삭제대상(	보험사코드, 증권번호, 납입회차) 
    
  --  2.마지막으로 업로드 했던 이전거 가져오기.
	 
	   -- drop table #tmp_이전최종자료
	 create table #tmp_이전최종자료(
	   보험사코드  varchar(20) null,
	   증권번호    varchar(50) null,
	   납입회차    int,
	   최종월도    varchar(6) null,
	   납입일자    varchar(8) null
	 )

	 insert into #tmp_이전최종자료
	  select a.보험사코드 , a.증권번호 , max(a.납입회차) 납입회차, max(a.최종월도) 최종월도, max(a.최종입금일) 납입일자
	  -- into #tmp_이전최종자료
	  from 계약_수금마스터 a(nolock)
	    inner join #tmp_삭제대상 b on a.보험사코드 = b.보험사코드 and a.증권번호 = b.증권번호 
       where a.수금반영일자 < @수금반영일자
	     and a.보험사코드 = @보험사코드
		group by  a.보험사코드 , a.증권번호
		  
     update a
	     set 이전_납입회차 = b.납입회차, 이전_최종월도=b.최종월도 , 이전_납입일자 = b.납입일자  
	    from #tmp_삭제대상 a
	    inner join #tmp_이전최종자료 b on a.보험사코드 = b.보험사코드 and a.증권번호 = b.증권번호 
	   
 --	 3. 삭제건 처리 및 계약마스터에 이전자료 셋팅
	  
	  -- 수금마스터 삭제
	  delete a
	   from 계약_수금마스터 a
	    inner join #tmp_삭제대상 b on a.보험사코드 = b.보험사코드 and a.증권번호 = b.증권번호 
       where a.수금반영일자  = @수금반영일자
	     and a.보험사코드    = @보험사코드
		 and a.수금번호 = @수금번호 
      
	  -- 수금업로드 삭제
	   delete a
	   from 계약_수금업로드 a
	    inner join #tmp_삭제대상 b on a.보험사코드 = b.보험사코드 and a.증권번호 = b.증권번호 
       where a.수금반영일자  = @수금반영일자
	     and a.보험사코드    = @보험사코드
		 and a.수금번호      = @수금번호 

      -- 계약마스터 , 이전상태로 변경.
	   update a set
	           최종납입월도 = case when isnull(b.이전_최종월도,'') = '' then a.최종납입월도 else b.이전_최종월도 end,
		       최종납입회차 = case when isnull(b.이전_납입회차,'') = '' then a.최종납입회차 else b.이전_납입회차 end,
			   최종납입일   = case when isnull(b.이전_납입일자,'') = '' then a.최종납입일   else b.이전_납입일자 end
			   /*
			   최종납입월도 =  b.이전_최종월도 ,
		       최종납입회차 =  b.이전_납입회차 ,
			   최종납입일   =  b.이전_납입일자  
			   */
			   , 수정사원코드 = @등록사원코드
			   , 수정일자 = getdate()
		  from 계약마스터 a
	    inner join #tmp_삭제대상 b on a.보험사코드 = b.보험사코드 and a.증권번호 = b.증권번호 
       -- where a.보험사코드 = @보험사코드

END	    