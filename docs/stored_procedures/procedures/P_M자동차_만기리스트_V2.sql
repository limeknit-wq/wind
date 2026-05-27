

-- =============================================
-- Author:	임준용
-- Create date: 2017.11.22
-- Description:	모바일 - 자동차만기리스트

-- exec P_M자동차_만기리스트_V2 1,10,'0','','admin'
-- =============================================
CREATE PROCEDURE [dbo].[P_M자동차_만기리스트_V2]
(
	@페이지번호    int -- 현재 페이지번호
    ,@레코드수     int -- 페이지당 출력할 레코드 갯수
	,@만기차월     varchar(20) = '' 
    ,@점포코드     varchar(20) = ''
    ,@수금사원코드 varchar(20) = ''
)
AS
BEGIN
	SET NOCOUNT ON;

    declare
        @n시작번호  int
        ,@n끝번호   int
        ,@n전체건수 int

    -- 페이징용 변수설정
    set @n시작번호 = ((@페이지번호 - 1) * @레코드수) + 1
    set @n끝번호 = @레코드수 * (@페이지번호)

    create table #TMP_만기(
        수금사원코드  varchar(15)
        ,수금사원명   varchar(50)
        ,구분         varchar(20)
        ,계약코드     numeric(18,0)
        ,보험사코드   varchar(15)
        ,보험사명     varchar(100)
        ,차량번호     varchar(30)
        ,계약일자     varchar(10)
        ,만기일자     varchar(10)
        ,계약자명     varchar(100)
        ,피보험자명   varchar(100)
        ,만기차월     int
        ,증권번호     varchar(50)
        ,계약자휴대폰 varchar(30)
        ,사업단명     varchar(100)
        ,본부명       varchar(100)
        ,지점명       varchar(100)
        ,센터명       varchar(100)
        ,팀명         varchar(100)
    )

    /* 2020-07-23 기준 본인것만 조회되도록 로직수정
    -- 대상사원조회
    select  사원코드,사원명
    into    #TMP_대상사원
    from    사원마스터v as a (nolock)
    inner join
            F_ORG_TopDown(@점포코드) as b
    on      a.직상점포코드 = b.점포코드

    -- 기초데이터 생성
    if @수금사원코드 <> ''
    begin
        delete from #TMP_대상사원 where 사원코드 <> @수금사원코드
    end
    */

    -- 기초데이터생성
    insert into #TMP_만기(
        수금사원코드
        ,수금사원명
        ,구분
        ,계약코드
        ,보험사코드
        ,보험사명
        ,차량번호
        ,계약일자
        ,만기일자
        ,계약자명
        ,피보험자명
        ,만기차월
        ,증권번호
        ,계약자휴대폰
        ,사업단명
        ,본부명
        ,지점명
        ,센터명
        ,팀명
    )
    select	a.수금사원코드
            ,a.수금사원명 as 수금사원명
            ,a.구분,a.계약코드,a.보험사코드,a.보험사명,a.차량번호,a.계약일자
            ,a.보험종료일자 as 만기일자
            ,a.계약자명
            ,a.피보험자명
            ,a.만기차월
            ,a.증권번호
            ,a.계약자휴대폰
            ,a.사업단명 as 사업단명
            ,a.본부명 as 본부명
            ,a.지점명 as 지점명
            ,a.센터명 as 센터명
            ,a.팀명 as 팀명
    from    자동차_계약마스터_NEW_V as a (nolock)
    /*
    inner join
            #TMP_대상사원 as b
    on      a.수금사원코드 = b.사원코드
    */
    where   만기차월 = @만기차월
    and     수금사원코드 = @수금사원코드

    select  row_number() over(order by 만기일자 desc) as 번호
            ,수금사원코드,수금사원명,구분,계약코드,보험사코드,보험사명
            ,차량번호,계약일자,만기일자,계약자명,피보험자명
            ,만기차월,증권번호,계약자휴대폰,사업단명,본부명,지점명
            ,센터명,팀명
    into    #TMP_결과
    from    #TMP_만기

    set @n전체건수 = @@ROWCOUNT

    create index Idx2 ON #TMP_결과(번호)

    select  번호
            ,수금사원코드
            ,수금사원명
            ,구분
            ,계약코드
            ,보험사코드
            ,보험사명
            ,차량번호
            ,left(계약일자, 4)+'-'+substring(계약일자 ,5 ,2)+'-'+right(계약일자, 2) as 계약일자
            ,left(만기일자, 4)+'-'+substring(만기일자 ,5 ,2)+'-'+right(만기일자, 2) as 만기일자
            ,계약자명
            ,피보험자명
            ,만기차월
            ,증권번호
            ,계약자휴대폰
            ,사업단명
                +case when isnull(본부명,'') = '' then '' else ' > '+본부명 end
                +case when isnull(지점명,'') = '' then '' else ' > '+지점명 end
                +case when isnull(센터명,'') = '' then '' else ' > '+센터명 end
                +case when isnull(팀명,'') = '' then '' else ' > '+팀명 end
            as 영업조직
            ,@n전체건수 as 전체건수
    from	#TMP_결과
    where   번호 between @n시작번호 and @n끝번호
END



