

 -- 신전산 MegaNet 반영 완료

-- exec TEST_P_수수료상세_기유지지급액업로드	'20170131','0000008', '130001'

CREATE proc [dbo].[TEST_P_수수료상세_기유지지급액업로드_MCB]
  @마감일자 varchar(10)='',
  @본부코드 varchar(15)='',
  @등록자	varchar(20)=''
as
begin
	set nocount on

	--삭제
	-- 2021.04.30 TEST_수수료상세_사원 테이블 삭제는 통합 SP에서 처리함
    --DELETE FROM TEST_수수료상세_사원 WHERE 업적년월 = LEFT(@마감일자,6) AND 본부코드 = @본부코드 AND 비고 = 'EXCEL';

	/*
	if @본부코드 = '0000000003'
	begin
    	update a 
		   set a.수금사원코드 = b.메가사번 
		  from TEST_수수료기유지지급액업로드 a
		       INNER JOIN 리치사원매칭$ b ON a.수금사원코드 = b.사번 and b.사번 <> '' 
	     WHERE A.마감월 = LEFT(@마감일자,6)

    	update a 
		   set a.지사장코드 = b.메가사번 
		  from TEST_수수료기유지지급액업로드 a
		       INNER JOIN 리치사원매칭$ b ON a.지사장코드 = b.사번 and b.사번 <> ''
		 WHERE A.마감월 = LEFT(@마감일자,6)
	end
	*/

	-- FC
	select 마감월, 수금사원코드, 보험사코드, 증권번호, min(계약일자) 계약일자, min(상품명) 상품명, sum(보험료) 보험료
	       ,sum(환산보험료) 환산보험료, 지급회차, sum(지급수수료) 지급수수료, min(수금사원코드) as 수령사원코드 
		   ,min(isnull(계약자명,'')) as 계약자명, min(isnull(상품종류,'')) as 상품종류
		   ,min(isnull(사업단장코드,'')) as 적립구분
		   ,max(계약상태) as 계약상태
		    ,max(구분) as 구분
			,max(비고) as 비고
	into	#결과FC
	from	TEST_수수료기유지지급액업로드 a (NOLOCK)
	where	마감월 = LEFT(@마감일자,6)
	AND     ISNULL(A.수금사원코드,'') <> ''
	and		exists (select 'x' from 사원마스터V b (NOLOCK) where b.사원코드 = a.등록자 and b.사업단 = @본부코드)
	group by 마감월, 수금사원코드, 보험사코드, 증권번호, 지급회차

	-- 지사장
	select	마감월, 지사장코드, 보험사코드, 증권번호, min(계약일자) 계약일자, min(상품명) 상품명, sum(보험료) 보험료, 
			sum(환산보험료) 환산보험료, 지급회차, sum(지사장수수료) 지사장수수료, min(수금사원코드) as 수령사원코드,
			min(isnull(계약자명,'')) as 계약자명, min(isnull(상품종류,'')) as 상품종류
		   ,min(isnull(사업단장코드,'')) as 적립구분
		   ,max(계약상태) as 계약상태
		    ,max(구분) as 구분
			,max(비고) as 비고
	into	#결과지사장
	from	TEST_수수료기유지지급액업로드 a (NOLOCK)
	where	마감월 = LEFT(@마감일자,6)
	AND     ISNULL(A.수금사원코드,'') <> ''
	and		exists (select 'x' from 사원마스터V b  (NOLOCK) where b.사원코드 = a.등록자 and b.사업단 = @본부코드)
	and		지사장코드 <> ''
	group by 마감월, 지사장코드, 보험사코드, 증권번호, 지급회차

	-- 지점장
	select	마감월, 지점장코드, 보험사코드, 증권번호, min(계약일자) 계약일자, min(상품명) 상품명, sum(보험료) 보험료, 
			sum(환산보험료) 환산보험료, 지급회차, sum(지점장수수료) 지점장수수료, min(수금사원코드) as 수령사원코드,
			min(isnull(계약자명,'')) as 계약자명, min(isnull(상품종류,'')) as 상품종류
		   ,min(isnull(사업단장코드,'')) as 적립구분
		   ,max(계약상태) as 계약상태
		    ,max(구분) as 구분
			,max(비고) as 비고
	into	#결과지점장
	from	TEST_수수료기유지지급액업로드 a (NOLOCK)
	where	마감월 = LEFT(@마감일자,6)
	AND     ISNULL(A.수금사원코드,'') <> ''
	and		exists (select 'x' from 사원마스터V b (NOLOCK) where b.사원코드 = a.등록자 and b.사업단 = @본부코드)
	and		지점장코드 <> ''
	group by 마감월, 지점장코드, 보험사코드, 증권번호, 지급회차

	-- 팀장
	select	마감월, 팀장코드, 보험사코드, 증권번호, min(계약일자) 계약일자, min(상품명) 상품명, sum(보험료) 보험료, 
			sum(환산보험료) 환산보험료, 지급회차, sum(팀장수수료) 팀장수수료, min(수금사원코드) as 수령사원코드,
			min(isnull(계약자명,'')) as 계약자명, min(isnull(상품종류,'')) as 상품종류
		   ,min(isnull(사업단장코드,'')) as 적립구분
		   ,max(계약상태) as 계약상태
		    ,max(구분) as 구분
			,max(비고) as 비고
	into	#결과팀장
	from	TEST_수수료기유지지급액업로드 a (NOLOCK)
	where	마감월 = LEFT(@마감일자,6)
	AND     ISNULL(A.수금사원코드,'') <> ''
	and		exists (select 'x' from 사원마스터V b (NOLOCK) where b.사원코드 = a.등록자 and b.사업단 = @본부코드)
	and		팀장코드 <> ''
	group by 마감월, 팀장코드, 보험사코드, 증권번호, 지급회차


	 -- 7. Excel Upllad Data 결과테이블에 추가 적용 : 2015.05.15 김종진 --------------------------------------------------------------------
	 --if exists(select 'x' from TEST_수수료기유지지급액업로드 where 마감월 = left(@마감일자,6))
	 --begin
			-- FC수수료
			insert into TEST_수수료상세_사원(업적년월,사원코드,본부코드,지사코드,지점코드,센터코드,팀코드,수수료명,제휴사,증권번호,회차,수수료구분,지급구분,수수료집계구분,상품명,납입보험료,환산보험료
                                      ,지급율,지급액,마감구분,수금사원코드,수수료구분명,비고,등록자,계약자,상품종류,계약일자,적립구분
									  ,계약상태,상품보종,엑셀비고)
			select LEFT(@마감일자,6)
			       ,b.사원코드

				   ,@본부코드  --※조직변경한 사람이 존재함으로 본부코드 고정
				   ,ISNULL(B.본부,'') AS 지사코드
				   ,ISNULL(B.지점,'') AS 지점코드
				   ,ISNULL(B.센터,'') AS 센터코드
				   ,ISNULL(B.팀,'')	  AS 팀코드

				   ,case when (a.지급수수료 > 0) 
				   	--     then case when (a.마감월 = left(a.계약일자,6) and a.지급회차 <= 1) then '초회수수료' else '유지수수료' end
				   	     then case when (a.마감월 = left(a.계약일자,6) and a.지급회차 <= 1) then '모집수수료' else '계약관리수수료' end
				   	     else '환수수수료' 
				    end as 수수료명
				   ,a.보험사코드 as 제휴사,a.증권번호,a.지급회차,'FC' as 수수료구분
				   ,case when (a.지급수수료 > 0) then '지급' else '환수' end as 지급구분
				   ,'환산' as 수수료집계구분,a.상품명,보험료 as 납입보험료,환산보험료 as 환산보험료,0 as 지급율,a.지급수수료
				   ,'Y' as 마감구분,a.수령사원코드,'' as 수수료구분,'EXCEL' as 비고,@등록자
				   ,a.계약자명, a.상품종류, a.계약일자
				   --,case when @본부코드 = '0000000008' then 적립구분 else '' end
				   ,case when @본부코드 = '0000000008' then '적립대상' else '' end -- 2022.02.07 손혜진 수정: 집계에서 적립대상 걸러지므로 일괄 적립대상 처리
				   ,a.계약상태,a.구분,a.비고
			from    #결과FC as a
					inner join 사원마스터v as b (NOLOCK) on a.수금사원코드 = b.사원코드 and b.사업단 = @본부코드
			where  마감월 = left(@마감일자,6)
			and	   a.지급수수료 <> 0

			-- 관리자수수료 : 지사장
			insert into TEST_수수료상세_사원(업적년월,사원코드,본부코드,지사코드,지점코드,센터코드,팀코드,수수료명,제휴사,증권번호,회차,수수료구분,지급구분,수수료집계구분,상품명,납입보험료,환산보험료
                                      ,지급율,지급액,마감구분,수금사원코드,수수료구분명,비고,등록자, 계약자, 상품종류, 계약일자,적립구분
									  ,계약상태,상품보종,엑셀비고)
	 		select LEFT(@마감일자,6)
			      ,a.지사장코드
				  
				   ,@본부코드  --※조직변경한 사람이 존재함으로 본부코드 고정
				   ,ISNULL(B.본부,'') AS 지사코드
				   ,ISNULL(B.지점,'') AS 지점코드
				   ,ISNULL(B.센터,'') AS 센터코드
				   ,ISNULL(B.팀,'')	  AS 팀코드

				  ,case when (a.지사장수수료 > 0) then '지사장수수료' else '지사장환수수수료' end as 수수료명
				  ,a.보험사코드 as 제휴사,a.증권번호,a.지급회차,'지사장' as 수수료구분
				  ,case when (a.지사장수수료 > 0) then '지급' else '환수' end as 지급구분
				  ,'환산' as 수수료집계구분,a.상품명,보험료 as 납입보험료,환산보험료 as 환산보험료,0 as 지급율,a.지사장수수료
				  ,'Y' as 마감구분,a.수령사원코드,'' as 수수료구분,'EXCEL' as 비고,@등록자
				  ,a.계약자명, a.상품종류, a.계약일자
				  ,case when @본부코드 = '0000000008' then '적립대상' else '' end
				  ,a.계약상태,a.구분,a.비고
			from    #결과지사장 as a
					inner join 사원마스터v as b	(NOLOCK) on a.지사장코드 = b.사원코드 and b.사업단 = @본부코드
			where  a.마감월 = left(@마감일자,6)
			and    isnull(a.지사장코드,'') <> ''
			and    a.지사장수수료 <> 0

			-- 관리자수수료 : 지점장
			insert into TEST_수수료상세_사원(업적년월,사원코드,본부코드,지사코드,지점코드,센터코드,팀코드,수수료명,제휴사,증권번호,회차,수수료구분,지급구분,수수료집계구분,상품명,납입보험료,환산보험료
                                      ,지급율,지급액,마감구분,수금사원코드,수수료구분명,비고,등록자, 계약자, 상품종류, 계약일자,적립구분
									  ,계약상태,상품보종,엑셀비고)
	 		select LEFT(@마감일자,6)
			      ,a.지점장코드
				  
				   ,@본부코드  --※조직변경한 사람이 존재함으로 본부코드 고정
				   ,ISNULL(B.본부,'') AS 지사코드
				   ,ISNULL(B.지점,'') AS 지점코드
				   ,ISNULL(B.센터,'') AS 센터코드
				   ,ISNULL(B.팀,'')	  AS 팀코드

				  ,case when (a.지점장수수료 > 0) then '지점장수수료' else '지점장환수수수료' end as 수수료명
				  ,a.보험사코드 as 제휴사,a.증권번호,a.지급회차,'지점장' as 수수료구분
				  ,case when (a.지점장수수료 > 0) then '지급' else '환수' end as 지급구분
				  ,'환산' as 수수료집계구분,a.상품명,보험료 as 납입보험료,환산보험료 as 환산보험료,0 as 지급율,a.지점장수수료
				  ,'Y' as 마감구분,a.수령사원코드,'' as 수수료구분,'EXCEL' as 비고,@등록자
				  ,a.계약자명, a.상품종류, a.계약일자
				  ,case when @본부코드 = '0000000008' then '적립대상' else '' end
				  ,a.계약상태,a.구분,a.비고
			from    #결과지점장 as a
					inner join 사원마스터v as b	(NOLOCK) on a.지점장코드 = b.사원코드 and b.사업단 = @본부코드
			where  a.마감월 = left(@마감일자,6)
			and    isnull(a.지점장코드,'') <> ''
			and    a.지점장수수료 <> 0

			-- 관리자수수료 : 팀장
			insert into TEST_수수료상세_사원(업적년월,사원코드,본부코드,지사코드,지점코드,센터코드,팀코드,수수료명,제휴사,증권번호,회차,수수료구분,지급구분,수수료집계구분,상품명,납입보험료,환산보험료
                                      ,지급율,지급액,마감구분,수금사원코드,수수료구분명,비고,등록자, 계약자, 상품종류, 계약일자,적립구분
									  ,계약상태,상품보종,엑셀비고)
	 		select LEFT(@마감일자,6)
			      ,a.팀장코드

				   ,@본부코드  --※조직변경한 사람이 존재함으로 본부코드 고정
				   ,ISNULL(B.본부,'') AS 지사코드
				   ,ISNULL(B.지점,'') AS 지점코드
				   ,ISNULL(B.센터,'') AS 센터코드
				   ,ISNULL(B.팀,'')	  AS 팀코드		  

				  ,case when (a.팀장수수료 > 0) then '팀장수수료' else '팀장환수수수료' end as 수수료명
				  ,a.보험사코드 as 제휴사,a.증권번호,a.지급회차,'팀장' as 수수료구분
				  ,case when (a.팀장수수료 > 0) then '지급' else '환수' end as 지급구분
				  ,'환산' as 수수료집계구분,a.상품명,보험료 as 납입보험료,환산보험료 as 환산보험료,0 as 지급율,a.팀장수수료
				  ,'Y' as 마감구분,a.수령사원코드,'' as 수수료구분,'EXCEL' as 비고,@등록자
				  ,a.계약자명, a.상품종류, a.계약일자
				  ,case when @본부코드 = '0000000008' then '적립대상' else '' end
				  ,a.계약상태,a.구분,a.비고
			from    #결과팀장 as a
					inner join 사원마스터v as b	(NOLOCK) on a.팀장코드 = b.사원코드 and b.사업단 = @본부코드
			where  a.마감월 = left(@마감일자,6)
			and    isnull(a.팀장코드,'') <> ''
			and    a.팀장수수료 <> 0

	 --end --end of 7:Excel Upload

end --end of procedure


(1 row affected)
