 
-- =============================================
-- Author:		임준용
-- Create date: 2017-03-06
-- Description:	사원원천징수 조회
-- 추가) 2020-03-10 구분 LIST (FC소득신고리스트 화면_조회)

-- exec P_사원_원천징수_조회 'S' ,'202003', '202003', '0000000000',  ''
-- exec P_사원_원천징수_조회 'NEMP' ,'20000101', '99991231'

-- select * from 사원_원천징수
-- select * from 사원마스터 where 사원코드 = ''

--	exec P_사원_원천징수_조회_TEST N'REPORT_INFO',N'201901',N'201912',NULL,N'M430884'
--	exec P_사원_원천징수_조회_TEST N'REPORT_LIST_ALL',N'201901',N'201912',NULL,N'M431545'

--	select * from 사원_원천징수 where 주민번호 = '7202011781117'
-- =============================================
CREATE PROCEDURE [dbo].[P_사원_원천징수_조회]
	 @구분       varchar(20) = '' -- S:조회, NEMP:사원코드 미메칭 , NBIRTH: 주민번호 미매칭
    ,@시작일자  varchar(10) = ''
    ,@종료일자  varchar(10) = ''
	,@점포코드  varchar(10) = '' 
    ,@사원코드  varchar(15) = ''
AS
BEGIN

	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    declare
--        @n시작월    varchar(6)
--        ,@n종료월   varchar(6) 

		@현재일자			VARCHAR(8)
		,@현재년			VARCHAR(4)
		,@현재월			VARCHAR(2)
		,@현재일			VARCHAR(2)
        ,@n사원코드			varchar(15)
		,@str사업자등록번호 varchar(20)
        ,@str법인명			varchar(100)
        ,@str대표명			varchar(100)
        ,@str사업자주소		varchar(600)
        ,@str사원명			varchar(50)
        ,@str지급일자		varchar(20)
		,@주민번호			varchar(13)
		,@귀속년월			varchar(6)
		,@외국인여부		varchar(1)
		,@str사업자주민번호	varchar(20)
		--,@주소				varchar(200)
		--,@상세주소			varchar(200)

--    set @n시작월 = left(@시작일자, 6)
--    set @n종료월 = left(@종료일자, 6)
	 
    set @n사원코드 = case when @사원코드 in('','00000','전체') then '%' else @사원코드 +'%' end

	select	@주민번호 = 주민번호 
	from	사원마스터V 
	where	사원코드 = @사원코드


	

	set @시작일자 = left(@시작일자,6)
    set @종료일자 = left(@종료일자,6)
    set @귀속년월 = left(@시작일자,6)
	
	--현재날자 가져오기(년,월,일 변환)
	SET @현재일자	= CONVERT(VARCHAR(8),GETDATE(),112);
	SET	@현재년		= LEFT(@현재일자,4)
	SET	@현재월		= SUBSTRING(@현재일자,5,2)
	SET	@현재일		= RIGHT(@현재일자,2)

    -- 사업자정보
    select  @str사업자등록번호 = STR_RELATION1
			,@str사업자주민번호 = STR_RELATION10
	        ,@str법인명 = STR_RELATION2
		    ,@str대표명 = STR_RELATION3
		    ,@str사업자주소 = STR_RELATION4
    from    sy_hrcode (nolock)
    where   cl_code ='HU210'
    and     cd_code not in ('*')

    -- 지급일자(발급일자 표시용)
    select @str지급일자 = left(지급일자,4)+' 년 '+substring(지급일자,5,2)+' 월 '+right(지급일자,2)+' 일'
    from (
        select  max(지급년월) as 지급일자
        from    사원_원천징수 (nolock)
        where   사원코드 = @사원코드
        and     귀속년월 between @시작일자 and @종료일자
        and     left(귀속년월,6) = @귀속년월
    ) as a	
    
    if @구분 = 'S' -- 조회
    begin
        select   a.일련번호
				,a.사원코드
                ,a.귀속년월
                ,a.지급년월 as 지급년월일
                ,a.성명     as 사원명
                ,a.주민번호 as 주민등록번호
                ,a.과표     as 지급총액
                ,a.소득세
                ,a.주민세   as 지방소득세
                ,a.세액계
                ,case a.내외국인
                    when 'k' then '내' -- 내국인
                    when 'f' then '외' -- 외국인
                    else a.내외국인
                end as 외국인구분
                ,b.사업단명, b.본부명,b.지점명,b.센터명,b.팀명
        from    사원_원천징수 a (nolock)
                inner join 사원마스터v b (nolock) on a.사원코드 = b.사원코드
				inner join F_ORG_TopDown(@점포코드) ORG on b.직상점포코드 = ORG.점포코드 
        where   귀속년월   between @시작일자 and @종료일자 
        and     a.사원코드     like @n사원코드
    end -- End of if : S

    if @구분 = 'NEMP' -- 사원코드 미매칭
    begin
        select  a.사원코드
                ,a.귀속년월
                ,a.지급년월 as 지급년월일
                ,a.성명     as 사원명
                ,a.주민번호 as 주민등록번호
                ,a.과표     as 지급총액
                ,a.소득세
                ,a.주민세   as 지방소득세
                ,a.세액계
                ,case a.내외국인
                    when 'k' then '내' -- 내국인
                    when 'f' then '외' -- 외국인
                    else a.내외국인
                end as 외국인구분
        from    사원_원천징수 a (nolock)
        where   귀속년월 between @시작일자 and @종료일자
        and     a.사원코드 not in(select b.사원코드 from 사원마스터 b (nolock))
    end -- End of if : NEMP

	if @구분 = 'NBIRTH' -- 사원코드 미매칭
    begin
        select  a.사원코드
                ,a.귀속년월
                ,a.지급년월 as 지급년월일
                ,a.성명     as 사원명
                ,a.주민번호 as 주민등록번호
                ,a.과표     as 지급총액
                ,a.소득세
                ,a.주민세   as 지방소득세
                ,a.세액계
                ,case a.내외국인
                    when 'k' then '내' -- 내국인
                    when 'f' then '외' -- 외국인
                    else a.내외국인
                end as 외국인구분
        from    사원_원천징수 a (nolock)
        where   귀속년월 between @시작일자 and @종료일자
        and     len(a.주민번호) <> 13
    end -- End of if : NBIRTH

	-- 리스트 화면 조회(인사조직 > 증명서발급관리 > FC소득신고리스트 조회용)
	if @구분 = 'LIST'
	begin
		select	b.사업단명
				, b.본부명
				, b.지점명
				, b.센터명
				, b.팀명
				, a.사원코드
				, a.성명 as 사원명
				, a.귀속년월 as 소득귀속년월
				, a.과표
				, '3.0' as 세율
				, a.소득세
				, a.주민세
				, a.세액계
				, a.지급년월
				, case when isnull(b.현주소1,'') = '' then b.주민등록지주소1 else b.현주소1 end as 주소 
				, a.내외국인
				, a.일련번호
		from	사원_원천징수 AS a
		inner join 
				사원마스터v AS b (nolock) 
		on		a.사원코드 = b.사원코드
		inner join 
				F_ORG_TopDown(@점포코드) c 
		on		b.직상점포코드 = c.점포코드
		where	a.귀속년월 between @시작일자 and @종료일자
		and		a.사원코드 LIKE @사원코드 + '%'
		order by  b.사업단, b.본부, b.지점, b.센터, b.팀, a.사원코드, a.지급년월
	end -- End of if : LIST

	-- 리스트 화면 조회(My메가 > 마이페이지 > FC소득신고출력 조회용)
    if @구분 = 'LIST_ALL'
    begin
        select	b.사업단명
				, b.본부명
				, b.지점명
				, b.센터명
				, b.팀명
				, a.사원코드
				, a.성명 as 사원명
				, a.귀속년월 as 소득귀속년월
				, a.과표
				, '3.0' as 세율
				, a.소득세
				, a.주민세
				, a.세액계
				, a.지급년월
				, case when isnull(b.현주소1,'') = '' then b.주민등록지주소1 else b.현주소1 end as 주소 
				, a.내외국인
		from	사원_원천징수 AS a
		inner join 
				사원마스터v AS b (nolock) 
		on		a.사원코드 = b.사원코드
		inner join 
				F_ORG_TopDown(@점포코드) c 
		on		b.직상점포코드 = c.점포코드
		where	a.귀속년월 between @시작일자 and @종료일자
		and		a.사원코드 LIKE @사원코드 + '%'
		order by  b.사업단, b.본부, b.지점, b.센터, b.팀, a.사원코드, a.지급년월
    end -- End of if

	    -- 레포트 - 기본정보
    if @구분 = 'REPORT_INFO'
    begin
        -- 조회

		declare @성명 varchar(100) = '';

		set @성명 =  (select distinct 성명 from	사원_원천징수 (nolock) where 귀속년월 = @종료일자 and 사원코드 = @사원코드)

		
		
		select	top 1 @외국인여부 = (case a.내외국인 when 'k' then 'F' -- 내국인
											   when 'f' then 'T' -- 외국인
											   else a.내외국인
											   end)
		from	사원_원천징수 as a
		where	사원코드 = @사원코드

        select  LEFT(@시작일자,4)+' 년' as 귀속년도
                ,@str사업자등록번호 as 사업자등록번호
                ,@str법인명 as 법인명
                ,@str대표명 as 대표명
                ,@str사업자주민번호 as 사업자주민번호
                ,@str사업자주소 as 사업자주소
                ,a.사원코드
                --,사원명+'('+case when isnull(지점명,'') = '' then 본부명 else 지점명 end +')' as 사원명
				,isnull(@성명,a.사원명) as 사원명
                ,left(a.주민번호,6)+'-'+right(a.주민번호,7) as 사원주민번호
				,case when isnull(a.현주소1,'') = '' then isnull(a.주민등록지주소1,'') else a.현주소1 end+' '+case when isnull(a.현주소2,'') = '' then isnull(a.주민등록지주소2,'') else a.현주소2 end AS 주소
				,case when isnull(a.현주소2,'') = '' then isnull(a.주민등록지주소2,'') else a.현주소2 end AS 상세주소
                ,@str지급일자 as 지급일자
                --,case when 외국인여부 = 'Y' then 'T' else 'F' end as 외국인여부
				,@외국인여부 as 외국인여부
				,'T' AS 원천징수영수증
				,'T' AS 보관용여부
				, @현재년+'년           '+@현재월+'월           '+@현재일+'일' AS 현재_년월일	
        from    사원마스터V (nolock) AS A
        where   a.사원코드 = @사원코드


    end -- End of if

    -- 레포트 - 사업소득리스트
    if @구분 = 'REPORT_LIST_ALL'
    begin
		--	drop table #TMP_원청징수기초데이터
		CREATE TABLE #TMP_원청징수기초데이터 ( --	drop table #TMP_원청징수기초데이터
			  지급년월		VARCHAR(8)
			, 귀속년월		VARCHAR(8)
			, 사원코드		VARCHAR(20)
			, 성명			VARCHAR(100)
			, 주민번호		VARCHAR(13)
			, 과표			NUMERIC(13, 0)
			, 소득세		NUMERIC(13, 0)
			, 주민세		NUMERIC(13, 0)
			, 세액계		NUMERIC(13, 0)
			, 내외국인		CHAR(1)
		)
		
		DECLARE @TMP INT
				, @TIME INT --변수선언
				, @귀속시작일자 varchar(6) = @시작일자
				, @귀속종료일자 varchar(6) = @종료일자
		
		SET @TMP = 0
		SET @TIME = DATEDIFF(MM,@귀속시작일자+'01', @귀속종료일자+'01')+1
		set @TIME = CONVERT(INT,@TIME)
		WHILE @TMP < @TIME
		BEGIN 
			INSERT INTO #TMP_원청징수기초데이터 (
				지급년월
				, 귀속년월
				, 사원코드, 성명, 주민번호
				, 과표, 소득세, 주민세, 세액계
				, 내외국인
			)	
			values (
				 CONVERT(VARCHAR(8),dateadd(d,-day(dateadd(m,1,@귀속시작일자+'01')), dateadd(m,1,@귀속시작일자+'01')),112)
				, CONVERT(VARCHAR(6),dateadd(d,-day(dateadd(m,1,@귀속시작일자+'01')), dateadd(m,1,@귀속시작일자+'01')),112)
				, '', '', ''
				, 0, 0, 0, 0
				, ''
			)
			set @귀속시작일자 = CONVERT(VARCHAR(8),DATEADD(MM,1+@TMP,@시작일자+'01'),112)
			SET	@TMP = @TMP + 1
		END;


		select    CONVERT(VARCHAR(8),DATEADD(D,-1,DATEADD(M,1,귀속년월+'01')),112) AS 지급년월
				, 귀속년월
				, a.사원코드
				, a.성명
				, a.주민번호
				, a.과표
				, a.소득세
				, a.주민세
				, a.세액계
				, a.내외국인
		INTO	#사원원천징수데이터
		from    사원_원천징수 a
		where   귀속년월 between @시작일자 and @종료일자
		and		(사원코드 = @사원코드 or 주민번호 = @주민번호)


		SELECT	-- 지급일자
                left(A.지급년월,4)			as 지급_년
                , substring(A.지급년월,5,2)	as 지급_월
                , right(A.지급년월,2)		as 지급_일
		
                -- 귀속년월
                , left(A.귀속년월,4)		as 귀속_년
                , right(A.귀속년월,2)		as 귀속_월
                
                --,차인지급액 as 지급총액
                , ISNULL(B.과표,A.과표)		as 지급총액
                , '3.0' + ' %'				as 세율
                -- ,소득액
                , ISNULL(B.소득세,A.소득세)	AS 소득세
                , ISNULL(B.주민세,A.주민세) AS 지방소득세
                , ISNULL(B.세액계,A.세액계) AS 세액계
				, ISNULL(B.성명,A.성명)		as 사원명
				, @str지급일자				as 지급일자
				, @str법인명				as 법인명
                , @str대표명				as 대표명
				, @현재년+'년   '+@현재월+'월   '+@현재일+' 일' AS 현재_년월일
		FROM	#TMP_원청징수기초데이터 A
		LEFT OUTER JOIN
				#사원원천징수데이터 B
		ON		A.귀속년월 = B.귀속년월
		order by A.지급년월

		--select  -- 지급일자
        --        left(지급년월,4)			as 지급_년
        --        , substring(지급년월,5,2)	as 지급_월
        --        , right(지급년월,2)			as 지급_일
		--
        --        -- 귀속년월
        --        , left(귀속년월,4)			as 귀속_년
        --        , right(귀속년월,2)			as 귀속_월
        --        
        --        --,차인지급액 as 지급총액
        --        , 과표						as 지급총액
        --        , '3.0' + ' %'				as 세율
        --        -- ,소득액
        --        , 소득세
        --        , 주민세					AS 지방소득세
        --        , 세액계
		--		, 성명						as 사원명
		--		, @str지급일자				as 지급일자
		--		, @str법인명				as 법인명
        --        , @str대표명				as 대표명
		--		, @현재년+'년   '+@현재월+'월   '+@현재일+' 일' AS 현재_년월일
        --from    #TMP_원청징수기초데이터 a
        ----where   a.주민번호 = @주민번호
        ----and     귀속년월 between @시작일자 and @종료일자
        ------and     left(귀속년월,6) = @귀속년월
		--order by 지급년월 


    end -- End of if

	if @구분 = 'REPORT_LIST'
	BEGIN
		select  -- 지급일자
                left(지급년월,4)			as 지급_년
                , substring(지급년월,5,2)	as 지급_월
                , right(지급년월,2)			as 지급_일
		
                -- 귀속년월
                , left(귀속년월,4)			as 귀속_년
                , right(귀속년월,2)			as 귀속_월
                
                --,차인지급액 as 지급총액
                , 과표						as 지급총액
                , '3.0' + ' %'				as 세율
                -- ,소득액
                , 소득세
                , 주민세					AS 지방소득세
                , 세액계
				, 성명						as 사원명
				, @str지급일자				as 지급일자
				, @str법인명				as 법인명
                , @str대표명				as 대표명
				, @현재년+'년   '+@현재월+'월   '+@현재일+' 일' AS 현재_년월일
        from    사원_원천징수 a
        where   a.주민번호 = @주민번호
        and     귀속년월 between @시작일자 and @종료일자
        --and     left(귀속년월,6) = @귀속년월
		order by 지급년월 
	END

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
