 
-- ==================================================
-- Author:		임준용
-- Create date: 2016-11-23
-- Description:	자동차 비교견적 계약이관

-- exec P_자동차_비교견적_계약이관_NEW '22주4604', '20160719', '1', '00018', ,'' ,'20160101' ,'130001'

-- select * from 자동차비교견적
-- select * from 자동차비교견적_결과
-- select * from 자동차비교견적_특별요율
-- select * from 자동차비교견적_추가부속품

-- select * from 자동차_계약마스터
-- select * from 자동차_특별요율
-- select * from 자동차_추가부속품
-- select * from 자동차_수납

-- select * from gasys.dbo.자동차_공용코드 where 대표코드 = '00028'
-- ==================================================
CREATE PROCEDURE [dbo].[P_자동차_비교견적_계약이관]
	@차량번호	        Varchar(20) = ''
	,@비교견적일자	    Varchar(10) = ''
	,@비교견적번호	    Varchar(5) = ''
	,@보험사코드        Varchar(12) = ''
	,@증권번호          Varchar(30) = ''
	,@계약일자          Varchar(10) = ''
	,@등록자            Varchar(15) = ''
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @MSG VARCHAR(300) = ''

	declare
		@str납입방법	varchar(12)		= ''
		,@n계약번호		numeric(18, 0)	= 0
		,@n일련번호		numeric(18, 0)	= 0

	create table #기초데이터(
		차량번호			varchar(20)
		,보험사코드			varchar(10) 
		,증권번호			varchar(50)
		,보험종목          varchar(50)
		,보험시작일자      varchar(10)
		,보험종료일자      varchar(10)
		,피보험자번호      varchar(15)
		,피보험자명        varchar(100)
		,수금사원코드      varchar(15) 
		,설계사원코드      varchar(15) 
		,계약상태          varchar(20) 
		,전계약사          varchar(10)
		,콜센터            varchar(50) 
		,보험료            numeric(18, 0) default 0
		,초회보험료        numeric(18, 0) default 0
		,납입방법          varchar(10) 
		,최종보험료        numeric(18)
		,계약일자          varchar(10)
		,보종              varchar(10) 
		,차량구분          varchar(30) 
		,년도              varchar(6)
		,차량분기          varchar(20) 
		,차량코드          varchar(12) 
		,등급              varchar(12) 
		,CC                varchar(20) 
		,톤_탑승자수       varchar(15) 
		,연식              varchar(10) 
		,차종코드          varchar(12) 
		,차량명            varchar(50) 
		,차량가액          numeric(18, 0) default 0
		,부속품가액        numeric(18, 0) default 0
		,차량합계          numeric(18, 0) default 0
		,일부가액          numeric(18, 0) default 0
		,연령한정          varchar(12) 
		,운전자한정        varchar(12) 
		,대인2             varchar(12) 
		,대물배상          varchar(12) 
		,자손자상          varchar(12) 
		,무보험차          varchar(12) 
		,자차손해          varchar(12) 
		,물적할증          varchar(12) 
		,자필서명일        varchar(10) 
		,마일리지적용      varchar(1) 
		,마일리지할인      varchar(12) 
		,연간주행거리      varchar(12) 
		,현재주행거리      varchar(12) 
		,블랙박스할인      varchar(1) 
		,주행거리할인      varchar(1) 
		,긴급출동          varchar(1) 
		,법적비용          varchar(1) 
		,지정1인번호       varchar(50) 
		,최저운전자번호    varchar(50) 
		,배우자번호        varchar(50) 
		,지정1인명         varchar(100)
		,최저운전자명      varchar(100)
		,배우자명          varchar(100)
		,피보험자HP        varchar(20) 
		,피보험자TEL       varchar(20) 
		,계약자관계        varchar(10) 
		,지정1인관계       varchar(10) 
		,피보험자전자주소	varchar(100)
		,피보험자우편번호	varchar(10) 
		,피보험자주소		varchar(100)
		,피보험자상세주소	varchar(100)
		,계약자명			varchar(100)
		,계약자HP			varchar(20) 
		,계약자TEL         varchar(20) 
		,계약자전자주소    varchar(100)
		,계약자은행코드    varchar(10) 
		,계약자계좌번호    varchar(50) 
		,가상계좌은행코드  varchar(10) 
		,가상계좌번호      varchar(50) 
		,계약자우편번호    varchar(10) 
		,계약자주소        varchar(100)
		,계약자상세주소    varchar(100)
		,기타사항          varchar(200)
		,등록자            varchar(15) 
    )

    -- 2024.10.22 유정목 추가 : 중복 발생 시 오류 반환
    -- 0. 중복 데이터 RAISERROR 발생
    IF EXISTS(SELECT 'X' FROM 자동차_계약마스터 (NOLOCK) WHERE 보험사코드 = @보험사코드 AND 증권번호 = @증권번호)
    BEGIN
        DECLARE @보험사명 VARCHAR(50) = ''

        SELECT  @보험사명 = NM_CODE
        FROM    SY_HRCODE (NOLOCK)
        WHERE   CL_CODE = 'IS01'
        AND     CD_CODE = @보험사코드

        SET	@MSG = '이미 등록된 계약입니다. 확인 후 다시 진행해주세요.' + CHAR(10)
                 + '보험사   : ' + @보험사명 + ' (' + @보험사코드 + ')' + CHAR(10)
                 + '증권번호 : ' + @증권번호

        RAISERROR(@MSG, 16, 1, '', '', '')
        RETURN
    END -- End of if
    

    -- 1. 기초데이터 생성
    insert into #기초데이터(
	    수금사원코드 ,설계사원코드 ,증권번호 ,계약일자
        ,보험종목 ,피보험자명 ,피보험자번호 ,차량번호 ,보험시작일자 ,보험종료일자 ,보험사코드 ,전계약사
	    ,차량구분 ,년도 ,차량분기 ,차량코드 ,등급 ,CC ,톤_탑승자수 ,연식 ,차종코드 ,차량명
        ,차량가액 ,부속품가액 ,차량합계 ,일부가액
        ,연령한정 ,운전자한정 ,대인2 ,대물배상 ,자손자상 ,무보험차 ,자차손해 ,물적할증
	    ,마일리지적용
        ,마일리지할인 ,연간주행거리 ,현재주행거리
        ,긴급출동
        ,지정1인번호 ,지정1인명 ,최저운전자번호 ,최저운전자명 ,배우자번호 ,배우자명 ,납입방법
        ,등록자
    )
    select  수금사원코드 ,담당 as 설계사원코드 ,@증권번호 as 증권번호 ,@계약일자 as 계약일자
            ,보험종목 ,피보험자명 ,피보험자번호 ,차량번호 ,보험시작일자 ,보험종료일자 ,@보험사코드 ,이전보험사
	        ,차량구분 ,년도 ,차량분기 ,차량코드 ,등급 ,CC ,톤_탑승자수 ,연식 ,차종코드 ,차량명
            ,차량가액 ,부속품가액 ,차량합계 ,일부가액
            ,연령한정 ,운전자한정 ,대인2 ,대물배상 ,자손자상 ,무보험차 ,자차손해 ,물적할증
	        ,case when 마일리지할인 = '0' then 'N' else 'Y' end as 마일리지적용
            ,마일리지할인 ,연간주행거리 ,현재주행거리
            ,case when 긴급출동 = '0' then 'N' else 'Y' end as 긴급출동
            ,지정1인번호 ,지정1인명 ,최저운전자번호 ,최저운전자명 ,배우자번호 ,배우자명 ,분납 as 납입방법
            ,@등록자
    from    자동차비교견적 (nolock)
    where   차량번호 = @차량번호
    and     비교견적일자 = @비교견적일자
    and     비교견적번호 = @비교견적번호


    -- 2. 보험료 설정
    update	#기초데이터
    set		초회보험료		= a.총보험료
	,		최종보험료		= a.총보험료
	from	자동차비교견적_결과 as a
	where	a.차량번호		= @차량번호
	and		a.비교견적일자	= @비교견적일자
	and		a.비교견적번호	= @비교견적번호
	and		a.보험사코드	= @보험사코드

    
    -- 3. 전계약사가 존재하는 경우 계약상태 갱신, 아닌 경우 신규로 설정
    update  #기초데이터
    set 계약상태 = case when isnull(전계약사,'') <> '' then '2' else '1' end


	-- 4-1. 신계약 업로드 테이블에 Insert
	-- 1) Temp 테이블에 먼저 Insert
	insert into 계약_자동차신계약업로드_TEMP(업적년월, 보험사코드, 증권번호, 영수일자
			, 보험개시일자, 보험종기일자, 피보험자, 피보험자주민번호, 차량번호
			, 보험료, 납입방법, 전보험사명, 사용인코드, 사원코드
			, 등록사원코드, 수정사원코드)
	select	left(계약일자, 6), a.보험사코드, 증권번호, 계약일자
			, 보험시작일자, 보험종료일자, 피보험자명, 피보험자번호, 차량번호
			, 초회보험료, 납입방법, 전계약사, isnull(b.사용인코드, ''), 수금사원코드
			, 등록자, 등록자
	from	#기초데이터 as a
			left outer join 사원_사용인코드 as b (nolock)
			on a.보험사코드 = b.보험사코드
			and a.수금사원코드 = b.사원코드
			and convert(varchar(8), getdate(), 112) between b.위촉일자 and b.해촉일자
	where	isnull(증권번호, '') <> ''

	-- 2) Temp 테이블의 Insert한 일련번호 받아오기
	select	@n일련번호 = @@IDENTITY

	-- 3) 업로드 테이블에 Insert
	insert into 계약_자동차신계약업로드(업적년월, 보험사코드, 증권번호, 일련번호, 영수일자
			, 보험개시일자, 보험종기일자, 피보험자, 피보험자주민번호, 차량번호
			, 보험료, 납입방법, 전보험사명, 모집사용인코드, 모집사원코드, 구분
			, 등록사원코드, 수정사원코드)
	select	left(계약일자, 6), a.보험사코드, 증권번호, @n일련번호, 계약일자
			, 보험시작일자, 보험종료일자, 피보험자명, 피보험자번호, 차량번호
			, 초회보험료, 납입방법, 전계약사, isnull(b.사용인코드, ''), 수금사원코드, '비교견적'
			, 등록자, 등록자
	from	#기초데이터 as a
			left outer join 사원_사용인코드 as b (nolock)
			on a.보험사코드 = b.보험사코드
			and a.수금사원코드 = b.사원코드
			and convert(varchar(8), getdate(), 112) between b.위촉일자 and b.해촉일자
	where	isnull(증권번호, '') <> ''
	and		not exists (
				select	'x'
				from	계약_자동차신계약업로드 (nolock)
				where	업적년월	= left(a.계약일자, 6)
				and		보험사코드	= a.보험사코드
				and		증권번호	= a.증권번호
			)


    -- 4-2. 기초데이터로 계약 등록
    insert into 자동차_계약마스터(
        수금사원코드 ,설계사원코드 ,증권번호 ,계약일자 ,계약상태
        ,보험종목 ,피보험자명 ,피보험자번호 ,차량번호 ,보험시작일자 ,보험종료일자 ,보험사코드
	    ,초회보험료 ,최종보험료 ,이전계약사
	    ,차량구분 ,년도 ,차량분기 ,차량코드 ,등급 ,CC ,톤탑승자수 ,연식 ,차종코드 ,차량명
        ,차량가액 ,부속품가액 ,차량합계 ,일부가액
        ,연령한정 ,운전자한정 ,대인2 ,대물배상 ,자손자상 ,무보험차 ,자차손해 ,물적할증
	    ,마일리지적용
        ,마일리지할인 ,연간주행거리 ,현재주행거리
        ,긴급출동
        ,지정1인번호 ,지정1인명 ,최저운전자번호 ,최저운전자명 ,배우자번호 ,배우자명 ,납입방법
        ,등록자
    )
	select  수금사원코드 ,설계사원코드 ,증권번호 ,계약일자 ,계약상태
            ,보험종목 ,피보험자명 ,피보험자번호 ,차량번호 ,보험시작일자 ,보험종료일자 ,보험사코드
	        ,초회보험료 ,최종보험료 ,전계약사
	        ,차량구분 ,년도 ,차량분기 ,차량코드 ,등급 ,CC ,톤_탑승자수 ,연식 ,차종코드 ,차량명
            ,차량가액 ,부속품가액 ,차량합계 ,일부가액
            ,연령한정 ,운전자한정 ,대인2 ,대물배상 ,자손자상 ,무보험차 ,자차손해 ,물적할증
	        ,마일리지적용
            ,마일리지할인 ,연간주행거리 ,현재주행거리
            ,긴급출동
            ,지정1인번호 ,지정1인명 ,최저운전자번호 ,최저운전자명 ,배우자번호 ,배우자명, 납입방법
            ,등록자
	from	#기초데이터


    -- 5.계약번호 조회
    select @n계약번호 = @@IDENTITY


    -- 6.특별요율 등록
    insert  into 자동차_특별요율(
        계약번호,특별요율코드,등록자
    )
    select  @n계약번호,특별요율코드,@등록자
    from    자동차비교견적_특별요율
    where   차량번호 = @차량번호
    and     비교견적일자 = @비교견적일자
    and     비교견적번호 = @비교견적번호


    -- 7.추가부속품 등록
    insert  into 자동차_추가부속품(
        계약번호,부속품코드,부속품금액,등록자
    )
    select  @n계약번호,부속품코드,부속품금액,@등록자
    from    자동차비교견적_추가부속품
    where   차량번호 = @차량번호
    and     비교견적일자 = @비교견적일자
    and     비교견적번호 = @비교견적번호


    -- 8. 납입방법에 따른 수납기본데이터 생성
    select @str납입방법 = 납입방법 from #기초데이터


    -- 9. 분납생성
    if @str납입방법 = '0' -- 일시납
    begin
        insert into 자동차_수납(
            계약번호 ,회차 ,수납구분 ,분납일자 ,최고일자 ,등록자
        )
        select  @n계약번호 ,1 as 회차 ,납입방법 ,보험시작일자 as 분납일자 ,보험시작일자 as 최고일자 ,@등록자
        from    #기초데이터
    end
    
    if @str납입방법 = '1' -- 2회분납
    begin
        insert into 자동차_수납(
            계약번호 ,회차 ,수납구분 ,분납일자 ,최고일자 ,등록자
        )
        select  @n계약번호 ,1 as 회차 ,납입방법 ,보험시작일자 as 분납일자 ,보험시작일자 as 최고일자 ,등록자
        from    #기초데이터
        union all
        select  @n계약번호
                ,2 as 회차
                ,납입방법
                -- 분납일자 : 보험시작일자로부터 5개월 후
                ,convert(varchar(10) ,dateadd(mm ,5 ,보험시작일자) ,112) as 분납일자
                -- 최고일자 : 분납일자를 기준으로 익월 -1일
                ,convert(varchar(10) ,dateadd(dd ,-2 ,left(convert(varchar(10) ,dateadd(mm ,7 ,보험시작일자) ,112), 6)+'01') ,112) as 최고일자
                ,등록자
        from    #기초데이터
    end -- End of if

    if @str납입방법 in('2' ,'3' ,'4' ,'5' ,'6') -- 연속2회납 ~ 연속6회납
    begin
        declare
            @str분납일자     varchar(10) = ''
            ,@n연속분납      int = 0
            ,@nRow           int = 2    

        -- 분납일자 : 보험시작일자가 1일인 경우 익월의 1일로 설정, 1일이 아닌 경우 보험시작일자의 익월 -1일
        select @str분납일자 = case
                                when right(보험시작일자, 2) = '01'
                                    then left(convert(varchar(10) ,dateadd(mm ,1 ,보험시작일자) ,112), 6)+'01'
                                else convert(varchar(10) ,dateadd(dd ,-1 ,dateadd(mm ,1 ,보험시작일자)) ,112)
                              end
        from #기초데이터

        -- 분납수 설정
        select  @n연속분납 = case @str납입방법
                    when '2' then  2 -- 연속2회납
                    when '3' then 3 -- 연속3회납
                    when '4' then 4 -- 연속4회납
                    when '5' then 5 -- 연속5회납
                    when '6' then 6 -- 연속6회납
                    else 0
                end

        -- 1회차 등록
        insert into 자동차_수납(
            계약번호 ,회차 ,수납구분 ,분납일자 ,최고일자 ,등록자
        )
        select  @n계약번호 ,1 as 회차 ,납입방법 ,보험시작일자 as 분납일자
        ,convert(varchar(10) ,dateadd(mm ,1 ,@str분납일자) ,112) as 최고일자
        ,등록자
        from    #기초데이터
        
        -- 분납수만큼 데이터 생성
        while @nRow < (@n연속분납 + 1)
        begin
            insert into 자동차_수납(
                계약번호 ,회차 ,수납구분 ,분납일자 ,최고일자 ,등록자
            )
            select  @n계약번호
                    ,max(회차)+1 as 회차
                    ,a.수납구분
                    -- 분납일자 : 보험시작일자가 1일인 경우 익월의 1일로 설정, 1일이 아닌 경우 보험시작일자의 익월 -1일
                    ,case
                        when right(max(b.보험시작일자), 2) = '01'
                            then left(convert(varchar(10) ,dateadd(mm ,@nRow ,max(b.보험시작일자)) ,112), 6)+'01'
                        else convert(varchar(10) ,dateadd(dd ,-1 ,dateadd(mm ,@nRow ,max(b.보험시작일자))) ,112)
                    end as 분납일자
                    -- 최고일자 : 분납일자 +1개월
                    ,case
                        when right(max(a.분납일자), 2) = '01'
                            then left(convert(varchar(10) ,dateadd(mm ,2 ,max(a.분납일자)) ,112), 6)+'01'
                        else convert(varchar(10) ,dateadd(mm ,2 ,max(a.분납일자)) ,112)
                    end as 최고일자
                    ,b.등록자
            from    자동차_수납 a, #기초데이터 b
            where   a.계약번호 = @n계약번호
            group by a.계약번호 ,a.수납구분 ,b.등록자

            set @nRow = @nRow + 1
        end -- End of while
    end -- End of if
END
