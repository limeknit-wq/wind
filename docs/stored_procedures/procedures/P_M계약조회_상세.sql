
-- =============================================
-- Author:	임준용
-- Create date: 2017-10-20
-- Description:	모바일-계약상세정보

-- =============================================
CREATE PROCEDURE [dbo].[P_M계약조회_상세]
(
    @제휴사    varchar(10) = ''
    ,@증권번호	varchar(50) = ''
)
AS
BEGIN
    SET NOCOUNT ON;

    create table #tmp계약(
        계약자명      varchar(100)
        ,피보험자명   varchar(100)
        ,보험사코드   varchar(10)
        ,보험사명     varchar(50)
        ,증권번호     varchar(50)
        ,상품명       varchar(100)
        ,계약일자     varchar(8)
        ,계약상태     varchar(20)
        ,모집사원코드 varchar(20)
        ,모집사원명   varchar(100)
        ,수금사원코드 varchar(20)
        ,수금사원명   varchar(100)
        ,영업조직     varchar(1000)
        ,종납월도     varchar(200)
        ,수납상태     varchar(200)
        ,납입보험료   numeric(18, 0)
        ,계약자휴대폰 varchar(15)
    )

    insert into #tmp계약(
        계약자명
        ,피보험자명
        ,보험사코드,보험사명,증권번호,상품명,계약일자
        ,계약상태
        ,수납상태
        ,모집사원코드,모집사원명
        ,수금사원코드,수금사원명
        ,영업조직
        ,종납월도
        ,납입보험료,계약자휴대폰
    )
    select  계약자명
            ,주피보험자명 as 피보험자명
            ,보험사코드,보험사명,증권번호,상품명,계약일자
            ,계약상태명 as 계약상태
            ,수납상태
            ,모집사원코드,모집_사원명
            ,수금사원코드,수금_사원명
            ,(수금_사업단명
                +case when isnull(수금_본부명,'') = '' then '' else '>'+수금_본부명 end
                +case when isnull(수금_지점명,'') = '' then '' else '>'+수금_지점명 end
                +case when isnull(수금_센터명,'') = '' then '' else '>'+수금_센터명 end
                +case when isnull(수금_팀명,'') = '' then '' else '>'+수금_팀명 end
            ) as 영업조직
            ,최종납입월도 as 종납월도
            ,실보험료
            ,'' as 계약자전화번호
    from    계약마스터2V as a (nolock) 
    where   보험사코드 = @제휴사
    and     증권번호 = @증권번호

    -- 메가, 2020-07-23, 본사테이블에 없는 경우 사업단데이터에서 가져오도록 추가
    if @@ROWCOUNT = 0
    begin
        insert into #tmp계약(
            계약자명
            ,피보험자명
            ,보험사코드,보험사명,증권번호,상품명,계약일자
            ,계약상태
            ,수납상태
            ,모집사원코드,모집사원명
            ,수금사원코드,수금사원명
            ,영업조직
            ,종납월도
            ,납입보험료,계약자휴대폰
        )
        select  계약자 as 계약자명
                ,피보험자 as 피보험자명
                ,보험사코드,보험사명,증권번호,상품명,계약일자
                ,계약상태명 as 계약상태
                ,수납상태
                ,모집사원코드
                ,모집사원명 as 모집_사원명
                ,수금사원코드
                ,수금사원명 as 수금_사원명
                ,(사업단명
                    +case when isnull(본부명,'') = '' then '' else '>'+본부명 end
                    +case when isnull(지점명,'') = '' then '' else '>'+지점명 end
                    +case when isnull(센터명,'') = '' then '' else '>'+센터명 end
                    +case when isnull(팀명,'') = '' then '' else '>'+팀명 end
                ) as 영업조직
                ,최종납입월도 as 종납월도
                ,납입보험료 as 실보험료
                ,'' as 계약자전화번호
        from    계약마스터_GA_2v as a (nolock) 
        where   보험사코드 = @제휴사
        and     증권번호 = @증권번호
    end -- End of if

    -- 결과
    select  계약자명,피보험자명,보험사코드,보험사명,증권번호,상품명,left(계약일자,4)+'-'+substring(계약일자,5,2)+'-'+right(계약일자,2) as 계약일자
            ,계약상태,모집사원명,수금사원명,영업조직
            ,left(종납월도,4)+'-'+right(종납월도,2) as 종납월도
            ,수납상태
            ,납입보험료 ,계약자휴대폰 as 연락처
    from    #tmp계약
END



