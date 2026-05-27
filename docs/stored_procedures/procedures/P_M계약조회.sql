
-- =============================================
-- Author:	임준용
-- Create date: 2017-10-15
-- Description:	모바일 - 계약정보 조회

-- exec P_M계약조회 1,20,'20170521','20171121','','','','','0000000001',''
-- exec P_M계약조회 1,20,'20171021','20171121','','','','실효','0000000001',''

-- exec P_M계약조회 1,20,'20180315','99991231','','','','','0000000001',''


-- =============================================
CREATE PROCEDURE [dbo].[P_M계약조회]
(
	@페이지번호    int -- 현재 페이지번호
    ,@레코드수     int -- 페이지당 출력할 레코드 갯수
    ,@시작일자     varchar(10) = ''
	,@종료일자     varchar(10) = ''
    ,@계약자명     varchar(100) = ''
	,@증권번호     varchar(15) = ''
	,@보험사코드   varchar(15) = ''
	,@수납상태     varchar(50) = ''
    ,@점포코드     varchar(15) = ''
    ,@수금사원코드 varchar(20) = ''
)   
AS
BEGIN
	SET NOCOUNT ON;

	declare 
		 @n계약자명   varchar(100)
		,@n증권번호   varchar(100)
		,@n보험사코드 varchar(100)
        
        ,@n시작번호   int
        ,@n끝번호     int
        ,@n전체건수   int

    -- 페이징용 변수설정
    set @n시작번호 = ((@페이지번호 - 1) * @레코드수) + 1
    set @n끝번호 = @레코드수 * (@페이지번호)

    set @시작일자 = replace(@시작일자,'-','')
    set @종료일자 = replace(@종료일자,'-','')

    set @n계약자명 = case when @계약자명 = '' then '%' else '%'+@계약자명+'%' end
    set @n증권번호 = case when @증권번호 = '' then '%' else '%'+@증권번호+'%' end
    set @n보험사코드 = case when @보험사코드 = '' then '%' else @보험사코드+'%' end

	create table #TMP_계약(
		수금사원코드 varchar(15)
        ,수금사원명  varchar(50)
        ,계약일자    varchar(8)
		,계약자명    varchar(100)
		,계약상태	 varchar(20)
		,수납상태	 varchar(20)
		,보험사코드  varchar(20)
        ,보험사명	 varchar(50)
		,상품명		 varchar(100)
		,증권번호	 varchar(50)
        ,사업단명    varchar(100)
        ,본부명      varchar(100)
        ,지점명      varchar(100)
        ,센터명      varchar(100)
        ,팀명        varchar(100)
	)
    -- create index Idx1 ON #TMP_계약(보험사코드,증권번호)

    -- 기초데이터 생성
	if @수금사원코드 <> ''
    begin
        insert into	#TMP_계약(
            수금사원코드
            ,수금사원명
            ,계약일자
            ,계약자명
            ,계약상태
            ,수납상태
            ,보험사코드
            ,보험사명
            ,상품명
            ,증권번호
            ,사업단명
            ,본부명
            ,지점명
            ,센터명
            ,팀명
        )
        select  a.수금사원코드
                ,a.수금_사원명 as 수금사원명
                ,a.계약일자,a.계약자명
                ,a.계약상태명 as 계약상태
                ,a.수납상태,a.보험사코드
                ,a.보험사명,a.상품명,a.증권번호
                ,수금_사업단명 as 사업단명
                ,수금_본부명 as 본부명
                ,수금_지점명 as 지점명
                ,수금_센터명 as 센터명
                ,수금_팀명 as 팀명
        from	계약마스터2V (nolock) as a
        where	a.계약일자 between @시작일자 and @종료일자
        and     a.수금사원코드 = @수금사원코드
        and		isnull(a.보종코드, '없음') in ('없음','생종','생보','생연','생저','생단','생실','생금','손보','손연','손저','손재','손실','일시','기타','일반')
        and     a.계약자명 like @n계약자명
	    and		a.증권번호 like @n증권번호
	    and		a.보험사코드 like @n보험사코드
    end
    else
    begin
        -- 점포코드 조회
        select  점포코드,사업단명,본부명,지점명,센터명,팀명
        into    #TMP_점포
        from    F_ORG_TopDown(@점포코드)

        insert into	#TMP_계약(
            수금사원코드
            ,수금사원명
            ,계약일자
            ,계약자명
            ,계약상태
            ,수납상태
            ,보험사코드
            ,보험사명
            ,상품명
            ,증권번호
            ,사업단명
            ,본부명
            ,지점명
            ,센터명
            ,팀명
        )
        select  a.수금사원코드
                ,a.수금_사원명 as 수금사원명
                ,a.계약일자,a.계약자명
                ,a.계약상태명 as 계약상태
                ,a.수납상태,a.보험사코드
                ,a.보험사명,a.상품명,a.증권번호,사업단명,b.본부명
                ,b.지점명,b.센터명,b.팀명
        from	계약마스터2V (nolock) as a
        inner join
                #TMP_점포 as b
        on      a.수금_직상점포 = b.점포코드  
        where	a.계약일자 between @시작일자 and @종료일자
        and		isnull(a.보종코드, '없음') in ('없음','생종','생보','생연','생저','생단','생실','생금','손보','손연','손저','손재','손실','일시','기타','일반')
        and     a.계약자명 like @n계약자명
	    and		a.증권번호 like @n증권번호
	    and		a.보험사코드 like @n보험사코드
    end

    -- 수납상태 적용
	if @수납상태 <> ''
	begin
		delete  a
		from	#TMP_계약 as a
		where	a.수납상태 <> @수납상태
	end

    -- 결과생성
    select  row_number() over(order by 계약일자 desc) as 번호
            ,수금사원코드,수금사원명,계약일자,계약자명,계약상태
            ,수납상태,보험사명,상품명,증권번호,보험사코드
            ,사업단명,본부명,지점명,센터명,팀명
    into    #TMP_결과
    from    #TMP_계약

    set @n전체건수 = @@ROWCOUNT

    create index Idx2 ON #TMP_결과(번호)

    -- 결과조회
    select  수금사원코드,수금사원명
            ,left(계약일자,4)+'-'+substring(계약일자,5,2)+'-'+right(계약일자,2) as 계약일자
            ,계약자명,계약상태,수납상태,보험사명,상품명
            ,보험사코드,증권번호,사업단명
            ,isnull(본부명,'') as 본부명
            ,isnull(지점명,'') as 지점명
            ,isnull(센터명,'') as 센터명
            ,isnull(팀명,'') as 팀명
            ,@n전체건수 as 전체건수
    from	#TMP_결과
    where   번호 between @n시작번호 and @n끝번호
END