
-- =============================================
-- Author:	임준용
-- Create date: 2017-11-20
-- Description:	모바일 - 계약정보 자동차 조회

-- exec P_M계약조회_자동차 1,20,'20160531','20170630','','','','','0000000001',''
-- exec P_M계약조회_자동차 1,20,'20170531','20170630','','','','','0000000001',''

-- exec P_M계약조회_자동차 1,20,'200000101','99991231','','','','','0000000000',''
-- =============================================
CREATE PROCEDURE [dbo].[P_M계약조회_자동차]
(
	@페이지번호    int -- 현재 페이지번호
    ,@레코드수     int -- 페이지당 출력할 레코드 갯수
    ,@시작일자     varchar(10) = ''
	,@종료일자     varchar(10) = ''
    ,@피보험자명   varchar(100) = ''
	,@증권번호     varchar(50) = ''
	,@차량번호     varchar(50) = ''
	,@보험사코드   varchar(15) = ''
    ,@점포코드     varchar(20) = ''
    ,@수금사원코드 varchar(20) = ''
)
AS
BEGIN
	SET NOCOUNT ON;

	declare 
		 @n피보험자명 varchar(100)
		,@n증권번호   varchar(100)
		,@n차량번호   varchar(100)
		,@n보험사코드 varchar(100)

        ,@n시작번호   int
        ,@n끝번호     int
        ,@n전체건수   int

    -- 페이징용 변수설정
    set @n시작번호 = ((@페이지번호 - 1) * @레코드수) + 1
    set @n끝번호 = @레코드수 * (@페이지번호)

	set @n피보험자명 = case when @피보험자명 = '' then '%' else '%'+@피보험자명+'%' end
    set @n증권번호 = case when @증권번호 = '' then '%' else '%'+@증권번호+'%' end
    set @n차량번호 = case when @차량번호 = '' then '%' else '%'+@차량번호+'%' end
    set @n보험사코드 = case when @보험사코드 = '' then '%' else @보험사코드+'%' end

    set @시작일자 = replace(@시작일자,'-','')
    set @종료일자 = replace(@종료일자,'-','')

    create table #TMP_계약(
        수금사원코드 varchar(15)
        ,수금사원명  varchar(50)
        ,구분        varchar(20)
        ,계약일자    varchar(10)
        ,계약코드    numeric(18,0)
        ,만기일자    varchar(10)
        ,피보험자명  varchar(200)
        ,보험사명    varchar(100)
        ,상품종류    varchar(50)
        ,증권번호    varchar(50)
        ,보험사코드  varchar(15)
        ,차량번호    varchar(50)
        ,사업단명    varchar(100)
        ,본부명      varchar(100)
        ,지점명      varchar(100)
        ,센터명      varchar(100)
        ,팀명        varchar(100)
        ,영업조직    varchar(800)
    )

    if @수금사원코드 <> ''
    begin
        insert into #TMP_계약(
            수금사원코드
            ,수금사원명
            ,구분
            ,계약일자
            ,계약코드
            ,만기일자
            ,피보험자명
            ,보험사명
            ,상품종류
            ,증권번호
            ,보험사코드
            ,차량번호
            ,사업단명
            ,본부명
            ,지점명
            ,센터명
            ,팀명
            ,영업조직
        )
        select  수금사원코드,수금사원명,구분,계약일자,계약코드
                ,보험종료일자 as 만기일자
                ,피보험자명,보험사명
                ,보험종목명 as 상품종류
                ,증권번호,보험사코드,차량번호,사업단명,본부명,지점명
                ,센터명,팀명,영업조직
        from    자동차_계약마스터_NEW_V (nolock)
        where   계약일자 between @시작일자 and @종료일자
        and     수금사원코드 = @수금사원코드
        and     피보험자명 like @n피보험자명
        and     증권번호   like @n증권번호
        and     차량번호   like @n차량번호
        and     보험사코드 like @n보험사코드
    end
    else
    begin
        -- 점포코드 조회
        select  점포코드,본부명,지사명,지점명,팀명
        into    #TMP_점포
        from    F_ORG_TopDown(@점포코드)

        insert into #TMP_계약(
            수금사원코드
            ,수금사원명
            ,구분
            ,계약일자
            ,계약코드
            ,만기일자
            ,피보험자명
            ,보험사명
            ,상품종류
            ,증권번호
            ,보험사코드
            ,차량번호
            ,사업단명
            ,본부명
            ,지점명
            ,센터명
            ,팀명
            ,영업조직
        )
        select  a.수금사원코드,a.수금사원명,a.구분,a.계약일자,a.계약코드
                ,a.보험종료일자 as 만기일자
                ,a.피보험자명,a.보험사명
                ,a.보험종목명 as 상품종류
                ,a.증권번호,a.보험사코드,a.차량번호,a.사업단명,a.본부명,a.지점명
                ,a.센터명,a.팀명,영업조직
        from    자동차_계약마스터_NEW_V as a (nolock)
        inner join
                #TMP_점포 as b
        on      a.수금사원점포코드 = b.점포코드
        where   a.계약일자 between @시작일자 and @종료일자
        and     a.피보험자명 like @n피보험자명
        and     a.증권번호   like @n증권번호
        and     a.차량번호   like @n차량번호
        and     a.보험사코드 like @n보험사코드
    end

    -- 결과생성
    select  row_number() over(order by 만기일자 desc) as 번호
            ,수금사원코드,수금사원명,구분,계약일자,계약코드
            ,만기일자,피보험자명,보험사명,상품종류,증권번호
            ,보험사코드,차량번호,사업단명,본부명,지점명,센터명
            ,팀명,영업조직
    into    #TMP_결과
    from    #TMP_계약

    set @n전체건수 = @@ROWCOUNT

    create index Idx2 ON #TMP_결과(번호)

    -- 결과조회
    select  번호,수금사원코드,수금사원명,구분,계약일자
            ,계약코드
            ,left(만기일자,4)+'-'+substring(만기일자,5,2)+'-'+right(만기일자,2) as 만기일자
            ,피보험자명,보험사명,상품종류,증권번호,보험사코드
            ,차량번호,사업단명,본부명,지점명,센터명,팀명
            ,영업조직
            ,@n전체건수 as 전체건수
    from	#TMP_결과
    where   번호 between @n시작번호 and @n끝번호
END



