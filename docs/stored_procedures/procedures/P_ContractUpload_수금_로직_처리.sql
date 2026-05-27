-- =============================================
-- Author:		 
-- Create date: 2019.12.16
-- Description:	수금 업로드 한 데이터 보험사별로 로직에 따라 처리

-- exec P_ContractUpload_수금_로직_처리 '201612', 'ISR202', 'G'
-- =============================================
CREATE PROCEDURE [dbo].[P_ContractUpload_수금_로직_처리](
	  @수금반영일자 varchar(8)	= ''
	, @보험사코드	varchar(10)	= ''
	, @패턴구분		varchar(10)	= ''    -- G : 보유계약여부체크...
	, @등록사원코드	varchar(10)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	declare
		@n전업적년월			varchar(8)
		, @n전전업적년월		varchar(8)
		, @n전월수금마감일		varchar(8)
		, @n전월수금마감여부	varchar(1)
		, @n당월수금마감일		varchar(8)
		, @n당월수금마감여부	varchar(1)

		, @n당월실효계약상태	varchar(50)
		
		, @n업적년월마지막일	varchar(8)

	select	@n전업적년월		= convert(varchar(6), dateadd(MM, -1, convert(datetime, @수금반영일자)), 112)
	select	@n전전업적년월		= convert(varchar(6), dateadd(MM, -2, convert(datetime, @수금반영일자)), 112)
	select	@n전월수금마감일	= 수금마감일자
			, @n당월수금마감일	= 당월수금마감일자
	from	계약_수금최종반영자동계산옵션(nolock)
	where	보험사코드 = @보험사코드

	select	@n업적년월마지막일	= convert(varchar(8), dateadd(dd, -1, dateadd(mm, 1,@수금반영일자)), 112)

	-- 미보유 보유계약건 처리...
	--if @패턴구분 ='G' begin
		
		UPDATE	A
		  SET  누락계약여부 = 1	 
		FROM   계약_수금업로드 AS A 
			LEFT OUTER JOIN	계약마스터 AS G(nolock) ON	A.보험사코드 = G.보험사코드	AND		A.증권번호 = G.증권번호
		where A.수금반영일자 = @수금반영일자
		  and A.보험사코드   = @보험사코드 
		  and G.증권번호 is null
    --end




	/*
	-- 수금 업로드 Temp 데이터 생성
	select	업적년월, a.보험사코드, 증권번호, 납입회차, a.일련번호, 수금반영일자, 수금인사용인
			, 소멸일자, 계약일자, 계약자명, 계약자연락처, 보험료, 입금보험료
			, 최종월도, 최종입금일, 이체일자, 수금방법, 납입방법, 'N' as 삭제대상여부
			, a.원수사계약상태, b.계약상태
	into	#계약_수금업로드
	from	계약_수금업로드 as a (nolock)
			left outer join 계약_계약상태값관리 as b (nolock)
			on a.보험사코드 = b.보험사코드
			and a.원수사계약상태 = b.원수사계약상태
			and b.구분 = '계약'
	where	업적년월		= @업적년월
	and		a.보험사코드	= @보험사코드
	and		a.등록사원코드	= @등록사원코드


	/* 수금 업로드 Temp Data 삭제 대상건 처리하는 부분 시작 */
	-- 수금 업로드한 데이터에서 조건에 따라 제거 처리
	/*
		선납 건 제거
		-> 최종입금일(년월) != 업적년월 and 최종월도 > 업적년월
		-> 최종월도가 업적년월의 이후 이고, 업적년월이 최종입금일(년월)과 다른 건 삭제
	*/
	if @보험사코드 = 'ISR101' -- 교보생명
	begin
		update	a
		set		삭제대상여부 = 'Y'
		from	#계약_수금업로드 as a
		where	최종입금일 <= @n전월수금마감일
		--where	left(최종입금일, 6) <> @업적년월
		and		최종월도 > @업적년월
		and		업적년월 = @업적년월


		update	a
		set		삭제대상여부 = 'N'
		from	#계약_수금업로드 as a
		where	최종월도 = convert(varchar(6), dateadd(mm, +1, @업적년월 + '01'), 112)

		IF @n당월수금마감여부 = '1'
		BEGIN
			update	a
			set		삭제대상여부 = 'N'
			from	#계약_수금업로드 as a
			where	삭제대상여부 = 'Y'
			and		최종입금일 = @n당월수금마감일
		END
		
	end

	if @보험사코드 = 'ISR202' -- 동부화재
	begin
		update	a
		set		삭제대상여부 = 'Y'
		from	#계약_수금업로드 as a
		where	보험료 < 0
 
	end

	-- 동부생명, 한화생명, MG손보, AIG손보 로직 반영
	/*
		1. 납입방법 = '일시납' 삭제
		2. 계약상태명 = 유지,완납,해약,효력상실 건 외 삭제
		3. 계약일 >= 업적년월 + '01' 삭제
		5. 최종월도 오름차순 전전월 이전건 삭제
		6. 최종월도 내림차순 정렬 : '최종월도 > 기준월' & '영수일자 =< 전월 수금마감일' 삭제
		7. 해약 : 소멸일자 >= 영수일자 삭제
		8. 효력상실 : 당월 실효건 제외하고 삭제
	*/
	if @보험사코드 in ('ISR102', 'ISR203', 'ISR107', 'ISR204', 'ISR112') -- 동부생명, 한화생명, MG손보, AIG손보, 메트라이프  
	begin
		
		--if @보험사코드 = 'ISR107' -- 한화생명
		--begin
		--	select @n당월실효계약상태 = '효력상실'
		--end
		--전체 반영 2016.12.07 김선숙 대리
		select @n당월실효계약상태 = '효력상실'

		-- 계약상태 조건 제외 (정상, 만기, 실효)
		update	a
		set		삭제대상여부 = 'Y'
		from	#계약_수금업로드 as a
		where	계약상태 not in ('C01', 'C06', 'C07', 'C10')		-- 'C10' 추가 2017.03.24

		update	a
		set		삭제대상여부 = 'Y'
		from	#계약_수금업로드 as a
		where	계약상태 = 'C10'
		and		원수사계약상태 IN ('납면','납입면제')		-- '납입면제' 추가 2017.03.24


		-- 납입방법 조건 제외
		update	a
		set		삭제대상여부 = 'Y'
		from	#계약_수금업로드 as a
				inner join 계약_계약상태값관리 as b
				on a.납입방법 = b.원수사계약상태
				and b.구분 = '납방'
				and b.계약상태 = '일시납'
				and b.보험사코드 = @보험사코드

		-- 계약일 조건 제외
		update	a
		set		삭제대상여부 = 'Y'
		from	#계약_수금업로드 as a
		where	계약일자 >= @업적년월 + '01'

		-- 최종월도 조건 제외
		-- 전전월 이전건 삭제
		update	a
		set		삭제대상여부 = 'Y'
		from	#계약_수금업로드 as a
		where	최종월도 < @n전전업적년월

		-- "최종월도 > 기준월" & "영수일자 =< 전월 수금마감일"
		update	a
		set		삭제대상여부 = 'Y'
		from	#계약_수금업로드 as a
		where	최종월도 > @업적년월
		and		최종입금일 <= @n전월수금마감일

		-- 해약 : 소멸일자 >= 영수일자
		update	a
		set		삭제대상여부 = 'Y'
		from	#계약_수금업로드 as a
		where	isdate(소멸일자) = 1
		and		보험사코드 <> 'ISR203'
		and		소멸일자 >= 최종입금일

		if @n당월실효계약상태 <> ''
		begin
			-- 효력상실 : 당월 실효건 제외
			update	a
			set		삭제대상여부 = 'Y'
			from	#계약_수금업로드 as a
			where	a.원수사계약상태 = @n당월실효계약상태
			and		DATEDIFF(mm, left(a.최종월도, 6)+'01', @업적년월 + '01') > 2

		end
	end

	-- 메트라이프, 농협생명만 로직 반영
	if @보험사코드 in ('ISR112', 'ISR116')
	begin
		-- 해약 : 소멸일자의 값이 유효하면서 업적년월에 포함되지 않은 건 제외
		update	a
		set		삭제대상여부 = 'Y'
		from	#계약_수금업로드 as a
		where	isdate(소멸일자) = 1
		and		소멸일자 not between @업적년월 + '01' and @n업적년월마지막일
	end

	-- KDB생명
	if @보험사코드 = 'ISR105' and @패턴구분 = '대상'
	begin
		--비월납 업적년월 보다 최종납입월도가 같거나 크면 삭제
			update	a
			set		삭제대상여부 = 'Y'
			from	#계약_수금업로드 as a
			where 업적년월 = @업적년월	
			and 업적년월  <= 최종월도
			and 납입방법 <> '1'
	end

	--
	if @보험사코드 = 'ISR205' -- 메리츠화재
	begin

		update	a
		set		삭제대상여부 = 'Y'
		from	#계약_수금업로드 as a
		where	업적년월 = @업적년월
		and		보험사코드 = @보험사코드
		and		isnull(최종입금일,'') = ''
		and		isnull(입금보험료,0) = 0
		and		최종월도 > @업적년월

	end
	/* 수금 업로드 Temp Data 삭제 대상건 처리하는 부분 끝 */


	/* 실제 Data Update 처리하는 부분 시작 */
	-- KDB생명
	if @보험사코드 = 'ISR105'
	begin
		-- 수금 '대상'건 일 때, 최종월도가 업적년월의 전월 전전월은 입금보험료 0 처리
		if @패턴구분 = '대상'
		begin
			update	a
			set		입금보험료 = 0
					, 수금상태 = 'IS02'
			from	계약_수금업로드 as a
			where	업적년월		= @업적년월
			and		보험사코드		= @보험사코드
			and		등록사원코드	= @등록사원코드
			and		최종월도 in (@n전업적년월, @n전전업적년월)
		end

		-- 증권번호 -> right(00000, 증권번호, 13) 으로 Update
		update	a
		set		증권번호 = right('00000' + 증권번호, 13)
		from	계약_수금업로드 as a
		where	업적년월		= @업적년월
		and		보험사코드		= @보험사코드
		and		등록사원코드	= @등록사원코드


	end

 -- 흥국화재 처리, ISR208
 
  if @보험사코드 IN ('ISR208')
	begin
	    --	1. 만기, 해지가 업적년월 이전 입금연월일(최종입금일)은 제외
        --   최종입금일 < 업적년월 은 제외
	   delete A
	   FROM	계약_수금업로드 A
		WHERE 업적년월 = @업적년월
		  AND 보험사코드 = @보험사코드
		  and 원수사계약상태 in ('만기','해지')
		  and 최종입금일 < @업적년월+'01'    
     
	   -- 2. 실납입보험료(1회분 에서 0 인 계약은 할인보험료에서 가져오기
       --  보험료 = 0 은 입금보험료에서 가져오기. 
	   update A set 보험료 = 입금보험료  
		 FROM	계약_수금업로드 A
		WHERE 업적년월 = @업적년월
		  AND 보험사코드 = @보험사코드
		  and 보험료 = 0

         update A set 입금보험료  =0
		 FROM	계약_수금업로드 A
		WHERE 업적년월 = @업적년월
		  AND 보험사코드 = @보험사코드 

       -- 3. 계약자 연락처에서 " 납입완료" 인것 중  입금연월일이 업적년월 이전인 계약 제외
	   delete A
	   FROM	계약_수금업로드 A
		WHERE 업적년월 = @업적년월
		  AND 보험사코드 = @보험사코드
		  and 계약자연락처 in ('납입완료')
		  and 최종입금일 < @업적년월+'01'   
		  
		-- 4. 계약자 연락처에서 "선납"포함 인것중 입급년월일이 업적년월 이전인 계약 제외
	   delete A
	   FROM	계약_수금업로드 A
		WHERE 업적년월 = @업적년월
		  AND 보험사코드 = @보험사코드
		  and 계약자연락처 like '%선납%'
		  and 최종입금일 < @업적년월+'01'   

	end

  

	--한화손보, 현대해상, 동부화재
	if @보험사코드 IN ('ISR206','ISR207' )
	begin

		--1. 최종입금일자 = "공란" 종납월 - 1m, ( 납방에 따라 - m 처리해주기 )		2016.12.16
		UPDATE A
		SET 최종월도 = 
				CASE WHEN A.납입방법 = '월납' THEN SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM,   -1, CONVERT(DATETIME, 최종월도 + '01')), 112), 1, 6)
					 WHEN A.납입방법 IN ('2월납','2개월납') THEN SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM,   -2, CONVERT(DATETIME, 최종월도 + '01')), 112), 1, 6)
					 WHEN A.납입방법 IN ('3월납','3개월납') THEN SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM,   -3, CONVERT(DATETIME, 최종월도 + '01')), 112), 1, 6)
					 WHEN A.납입방법 IN ('6월납','6개월납') THEN SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM,   -6, CONVERT(DATETIME, 최종월도 + '01')), 112), 1, 6)
					 WHEN A.납입방법 IN ('년납','연납')  THEN SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM,   -12, CONVERT(DATETIME, 최종월도 + '01')), 112), 1, 6)
					 ELSE 최종월도
				END 
		FROM	계약_수금업로드 A
		WHERE	업적년월 = @업적년월
		AND		보험사코드 = @보험사코드
		AND		ISNULL(최종입금일,'') = ''
		
		--2. 입금일자 <>"공란" 중 보험료 = 0 , 보유계약보험료 반영					2016.12.16
		UPDATE	 A
		SET A.보험료 = B.원보험료 
		FROM	계약_수금업로드 A
			LEFT OUTER JOIN 계약마스터 B ON A.증권번호 = B.증권번호 AND B.보험사코드 = @보험사코드
		WHERE	A.업적년월 = @업적년월
		AND		A.보험사코드 = @보험사코드
		AND		ISNULL(A.최종입금일,'') <> ''
		AND		ISNULL(A.보험료,0) = 0
		AND		B.증권번호 IS NOT NULL
		 
	end

	if @보험사코드 = 'ISR202' -- 동부화재 , 납입회차 처리...
	begin
		 
		--1. 최종입금일자 = "공란" 종납월 - 1m, ( 납방에 따라 - m 처리해주기 )		2016.12.16
		UPDATE A
		SET 최종월도 = 
				CASE --WHEN A.납입방법 = '월납' THEN SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM,   -1, CONVERT(DATETIME, 최종월도 + '01')), 112), 1, 6)
					 WHEN A.납입방법 IN ('2월납','2개월납') THEN SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM,   -2, CONVERT(DATETIME, 최종월도 + '01')), 112), 1, 6)
					 WHEN A.납입방법 IN ('3월납','3개월납') THEN SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM,   -3, CONVERT(DATETIME, 최종월도 + '01')), 112), 1, 6)
					 WHEN A.납입방법 IN ('6월납','6개월납') THEN SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM,   -6, CONVERT(DATETIME, 최종월도 + '01')), 112), 1, 6)
					 WHEN A.납입방법 IN ('년납','연납')  THEN SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM,   -12, CONVERT(DATETIME, 최종월도 + '01')), 112), 1, 6)
					 ELSE 최종월도
				END 
		FROM	계약_수금업로드 A
		WHERE	업적년월 = @업적년월
		AND		보험사코드 = @보험사코드
		--AND		ISNULL(최종입금일,'') = ''

	end

	if @보험사코드 IN ('ISR205')
	begin
		--메리츠화재 이체일자
		UPDATE	A
		SET		A.이체일자 = CASE WHEN ISNULL(CHARINDEX('/', A.이체일자),0) = 0
							  THEN ''
							  ELSE RIGHT(A.이체일자, LEN(A.이체일자)-CHARINDEX('/', A.이체일자)) + '일'
							  END
		
		FROM	계약_수금업로드 A
			
		WHERE	A.업적년월 = @업적년월
		AND		A.보험사코드 = @보험사코드


	end

	if @보험사코드 = 'ISR210' -- 삼성화재
	begin

		update	a
		set		삭제대상여부 = 'Y'
		from	#계약_수금업로드 as a
		where	업적년월 = @업적년월
		and		보험사코드 = @보험사코드
		and		ISNULL(납입방법,'') <> '월납'
		and		isnull(최종입금일,'') < @업적년월+'01'

	end


	/* 실제 Data Update 처리하는 부분 끝 */


	-- 수금 업로드 Temp Data와 매칭되는 실제 Data 삭제 처리
	delete	a
	from	계약_수금업로드 as a
			inner join #계약_수금업로드 as b
			on a.업적년월 = b.업적년월
			and a.보험사코드 = b.보험사코드
			and a.증권번호 = b.증권번호
			and a.납입회차 = b.납입회차
			and a.일련번호 = b.일련번호
	where	b.삭제대상여부 = 'Y'
	*/
END

