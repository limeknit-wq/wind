-- =============================================
-- Author: 임준용
-- Create date: 2018.05.11
-- Description:	사원별 수수료조회

-- exec P_M수수료조회_사원별_V2 '2021-03','M217964'
-- =============================================
CREATE PROCEDURE [dbo].[P_M수수료조회_사원별_V2]
(
    @업적월     varchar(8) = ''
	,@사원코드	varchar(20) = ''
)
AS
BEGIN
	SET NOCOUNT ON;

	declare
        @n업적년월  varchar(6)
        ,@s본부코드 varchar(10)

        ,@n신계약수수료     numeric(18,0)
		,@n유지계약수수료   numeric(18,0)
		,@nOVR수수료        numeric(18,0)
        ,@n기타수수료       numeric(18,0)
        ,@n기타지급세전물품 numeric(18,0)
		,@n과표합계         numeric(18,0)
        ,@n세금             numeric(18,0)
        ,@n세금_기공제      numeric(18,0)
        ,@n세후지급액       numeric(18,0)
		,@n세후지급공제     numeric(18,0)
        ,@n기지급공제       numeric(18,0)
        ,@n최종세후지급액   numeric(18,0)
        ,@n적립금액         numeric(18,0)
        ,@n실지급액         numeric(18,0)

	create table #tmpData(
        지급일자  varchar(8)
        ,사원코드 varchar(20)
        ,사원명   varchar(50)
        ,항목명   varchar(100)
        ,금액     numeric(18,0) default 0
        ,상세여부 char(1)
        ,상세구분 varchar(100)
        ,강조여부 char(1)
        ,재직구분 varchar(30)
        ,직책명   varchar(50)
        ,본부명   varchar(50)
        ,지사명   varchar(50)
        ,지점명   varchar(50)
        ,센터명   varchar(50)
        ,팀명     varchar(50)
	)

	set @n업적년월 = replace(@업적월,'-','');
	set @n업적년월 = left(@n업적년월,'6')
    
    select  @s본부코드 = 사업단
    from    사원마스터_시점별V (nolock) 
    where   @n업적년월 between left(시작년월,6) and left(종료년월,6)
    and     사원코드 = @사원코드
    
    -- 개인오픈일이 설정된 경우만 조회가능
    if not Exists(
        select  'X'
        from    마감마스터 (nolock)
        where   마감년월 = @n업적년월
        and     본부코드 = @s본부코드
        and     급여개인오픈일 <= convert(varchar(8),getdate(),112)
    )
    begin
        select 'X' as 지급일자
                ,'급여 확인가능 기간이 아닙니다.' as 항목명

        return
    end -- End of if

    if @s본부코드 = '0000000003'
    begin

    print(1)

        -- 1.기초데이터 생성
        select	@n신계약수수료 = isnull(sum(지급액),0)
        from	수수료상세_사원_메가리치 (nolock)
        where	업적년월 = @n업적년월
        and		사원코드 = @사원코드
        and     수수료명 in('초회수수료','')
        -- and		지급구분 in('지급','환수')
        and     수수료구분 = 'FC'

        select	@n유지계약수수료 = isnull(sum(지급액),0)
        from	수수료상세_사원_메가리치 (nolock)
        where	업적년월 = @n업적년월
        and		사원코드 = @사원코드
        and     수수료명 = '유지수수료'
        -- and		지급구분 in('지급','환수')
        and     수수료구분 = 'FC'

        select	@n기타수수료 = isnull(sum(지급액),0)
        from	수수료상세_사원_메가리치 (nolock)
        where	업적년월 = @n업적년월
        and		사원코드 = @사원코드
        and     수수료명 not in('초회수수료','','유지수수료')
        -- and		지급구분 in('지급','환수')
        and     수수료구분 = 'FC'

        -- 2.OVR수수료
        select	@nOVR수수료 = isnull(sum(지급액),0)
        from    수수료상세_사원_메가리치 (nolock)
        where   업적년월 = @n업적년월
        and     사원코드 = @사원코드
        and		수수료구분	not in ('FC', '예외처리')
        and		지급구분	in ('지급', '환수')
        
        select	@n적립금액 = isnull(금액,0)
        from    Pay_수수료적립V (nolock)
        where   사원코드 = @사원코드
        and     left(적립일자,6) = @n업적년월

        select  @n기타지급세전물품 = isnull(기타지급세전물품,0)
                ,@n과표합계        = isnull(세전지급액,0)
                ,@n세금            = isnull((소득세 + 주민세 + 부가세),0)
                ,@n세금_기공제     = isnull(기타공제세전,0)
                ,@n세후지급액      = isnull(세후지급액,0)
                ,@n기지급공제      = isnull(기타지급세전,0)
                ,@n최종세후지급액  = isnull((세후지급액 - 기타지급세전),0)
                ,@n세후지급공제    = isnull((기타지급세후 - 기타공제세후),0)
                ,@n실지급액        = isnull(실지급액,0)
        from    수수료집계_사원_메가리치 (nolock)
        where   업적년월 = @n업적년월
        and		사원코드 = @사원코드
    end
    else 
    begin
         -- 1.기초데이터 생성
        select	@n신계약수수료 = isnull(sum(지급액),0)
        from	수수료상세_사원 (nolock)
        where	업적년월 = @n업적년월
        and		사원코드 = @사원코드
        and     수수료명 in('초회수수료','')
        -- and		지급구분 in('지급','환수')
        and     수수료구분 = 'FC'

        select	@n유지계약수수료 = isnull(sum(지급액),0)
        from	수수료상세_사원 (nolock)
        where	업적년월 = @n업적년월
        and		사원코드 = @사원코드
        and     수수료명 = '유지수수료'
        -- and		지급구분 in('지급','환수')
        and     수수료구분 = 'FC'

        select	@n기타수수료 = isnull(sum(지급액),0)
        from	수수료상세_사원 (nolock)
        where	업적년월 = @n업적년월
        and		사원코드 = @사원코드
        and     수수료명 not in('초회수수료','','유지수수료')
        -- and		지급구분 in('지급','환수')
        and     수수료구분 = 'FC'

        -- 2.OVR수수료
        select	@nOVR수수료 = isnull(sum(지급액),0)
        from    수수료상세_사원 (nolock)
        where   업적년월 = @n업적년월
        and     사원코드 = @사원코드
        and		수수료구분	not in ('FC', '예외처리')
        and		지급구분	in ('지급', '환수')
        
        select	@n적립금액 = isnull(금액,0)
        from    Pay_수수료적립V (nolock)
        where   사원코드 = @사원코드
        and     left(적립일자,6) = @n업적년월

        select  @n기타지급세전물품 = isnull(기타지급세전물품,0)
                ,@n과표합계        = isnull(세전지급액,0)
                ,@n세금            = isnull((소득세 + 주민세 + 부가세),0)
                ,@n세금_기공제     = isnull(기타공제세전,0)
                ,@n세후지급액      = isnull(세후지급액,0)
                ,@n기지급공제      = isnull(기타지급세전,0)
                ,@n최종세후지급액  = isnull((세후지급액 - 기타지급세전),0)
                ,@n세후지급공제    = isnull((기타지급세후 - 기타공제세후),0)
                ,@n실지급액        = isnull(실지급액,0)
        from    수수료집계_사원 (nolock)
        where   업적년월 = @n업적년월
        and		사원코드 = @사원코드
    end -- End of if-else

    insert into #tmpData(금액,항목명,상세여부,상세구분,강조여부)
	select @n신계약수수료,'신계약수수료','Y','신계약수수료','N'
    union all select @n유지계약수수료,'유지계약수수료','Y','유지계약수수료','N'
    union all select @nOVR수수료,'OVR수수료','Y','OVR수수료','N'
    union all select @n기타수수료,'기타수수료','Y','기타수수료','N'
    union all select @n기타지급세전물품,'기타지급세전물품','N','기타지급세전물품','N'
    union all select @n과표합계,'과표합계','Y','과표합계','N'
    union all select @n세금,'세금','N','세금','N'
    union all select @n세금_기공제,'세금_기공제','N','세금_기공제','N'
    union all select @n세후지급액,'세후지급액','N','세후지급액','N'
    union all select @n세후지급공제,'세후지급공제','N','세후지급공제','N'
    union all select @n기지급공제,'기지급공제','N','기지급공제','N'
    union all select @n최종세후지급액,'최종세후지급액','N','최종세후지급액','N'
    union all select @n적립금액,'적립금액','N','적립금액','N'
    union all select @n실지급액,'실지급액','N','실지급액','Y'

    update  a
    set     a.지급일자 = @n업적년월
            ,a.사원코드 = @사원코드
    from    #tmpData as a

    -- 4.사원정보 추가
    update  a
    set     a.사원명 = b.사원명
            ,a.재직구분 = b.재직구분명
            ,a.직책명 = b.직책
            ,a.본부명 = b.사업단명
            ,a.지사명 = isnull(b.본부명,'')
            ,a.지점명 = isnull(b.지점명,'')
            ,a.센터명 = isnull(b.센터명,'')
            ,a.팀명 = isnull(b.팀명,'')
    from    #tmpData as a
    inner join
            사원마스터v as b (nolock)
    on      a.사원코드 = b.사원코드

    select * from #tmpData
    return 

    -- 5.결과
	select	left(지급일자,4) + '-' + substring(지급일자,5,2) as 지급년월_F
            ,지급일자,사원코드,사원명,재직구분,직책명
            ,본부명,지사명,지점명,팀명
            ,isnull(신계약수수료,0) as 신계약수수료
            ,isnull(유지계약수수료,0) as 유지계약수수료
			,isnull(OVR수수료,0) as OVR수수료
            ,isnull(기타수수료,0) as 기타수수료 
            ,기타지급세전물품
            ,과표합계
            ,세금
            ,세금_기공제
            ,세후지급액
            ,기지급공제
            ,최종세후지급액
            ,세후지급공제
            ,적립금액
            ,실지급액
	from	#tmpData
END


