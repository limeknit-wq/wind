 -- 신전산 MegaNet 반영 완료 
-- ==================================================
-- Author:		임준용
-- Create date: 2016-04-09
-- Description:	수수료 지급기준 조회

-- exec P_지급_수입기준사원지급율_조회 'ALL' ,'0000001' ,'0000080' ,'0000558' ,''
-- ==================================================
CREATE PROCEDURE [dbo].[P_지급_수입기준사원지급율_조회]
 @조회기준     varchar(5) = '' -- '' : 현재규정, ALL : 전체규정
,@본부코드     varchar(10) = ''
,@지사코드     varchar(10) = ''
,@지점코드     varchar(10) = ''
,@팀코드       varchar(10) = ''
,@사원코드     varchar(10) = ''
AS
BEGIN
    SET NOCOUNT ON;

	declare
        @n현재일자 varchar(8) -- 시스템상의 현재일자
        ,@NO_RULE_DATE varchar(8) -- 규정이 등록되지 않은 사원의 시작일자
        ,@LAST_DATE varchar(8) = '99991231'

    -- 현재일자 설정
    select @n현재일자 = convert(varchar(8), getdate(), 112)
   
    -- 1. 미등록 규정 시작일자 설정 -------------------------------------------------------------------
    -- 규정이 등로되지 않은 사원에 대한 시작일자 설정
    -- 제휴사 구분 ,상품보종이 전체인 현재규정 시작일자 구하기
    select  @NO_RULE_DATE = isnull(max(b.시작일자), @n현재일자)
    from    사원마스터V a (nolock)
            left outer join 지급_수입기준사원지급율 b on a.사원코드 = b.사원코드
    where   @n현재일자 between b.시작일자 and b.종료일자
    and     a.사업단 = @본부코드
    and     a.본부 like '%' + @지사코드 + '%'
    and     a.지점 like '%' + @지점코드 + '%'
    and     a.센터 like '%' + @팀코드 + '%'
    --and     a.직책명 in ('FC' ,'팀장', '지점장', '본부장')
    and     b.보험사코드 = '00000'
    and     b.보험사구분 = '전체'
    and     b.상품보종 = '전체'
    and     a.사원코드 <> '130001'
	-- and		a.재직구분 in('재직','위촉')
        
     -- 2. 전체규정인 경우
    if @조회기준 = '전체'
    begin
        select @n현재일자 = '20000101'
    end

    -- 3. 조회 ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

    if @사원코드 <> '' -- 특정사원 조회
    begin
       select   a.사원코드 ,a.사원명 ,a.직책 as 직급 ,isnull(b.시작일자, @NO_RULE_DATE) as 시작일자 ,isnull(b.종료일자, @LAST_DATE) as 종료일자 ,isnull(b.보험사구분, '전체') as 보험사구분 ,isnull(b.보험사코드, '00000') as 보험사코드
                ,isnull(case when b.보험사코드 = '00000' then '전체' else (select NM_CODE from SY_HRCODE where CL_CODE = 'IS01' AND CD_CODE = b.보험사코드) end, '전체') as 보험사명
                ,isnull(b.선지급개월, 0) as 선지급개월 ,isnull(b.상품보종, '전체') as 상품보종
                ,isnull(b.초회지급율, 0) as 초회수수료 ,isnull(b.유지지급율, 0) as 유지수수료 ,isnull(b.일반지급율, 0) as 일반수수료
                ,isnull(b.자동차지급율, 0) as 자동차수수료 ,isnull(b.수금지급율, 0) as 수금수수료
                ,a.사업단 본부코드 ,a.사업단명 본부명 ,isnull(a.본부, '') as 지사코드 
				,isnull(a.본부명, '') as 지사명 ,isnull(a.지점, '') as 지점코드 
				,isnull(a.지점명, '') as 지점명 
				,isnull(a.센터, '') as 센터코드 ,isnull(a.센터명, '') as 센터명
				,isnull(a.팀, '') as 팀코드 ,isnull(a.팀명, '') as 팀명
        from    사원마스터v a (nolock)
                left outer join 지급_수입기준사원지급율 b on a.사원코드 = b.사원코드
        where   a.사원코드 = @사원코드
        and     (@n현재일자 between b.시작일자 and  b.종료일자 or isnull(b.시작일자, '') = '')
        --and     a.직책명 in ('FC' ,'팀장', '지점장', '본부장')
		--and		a.재직구분 in('재직','위촉')

        return
    end -- End of if : 특정사원 조회

    -- 조직으로 조회
    select  a.사원코드 ,a.사원명 ,a.직책 as 직급 ,isnull(b.시작일자, @NO_RULE_DATE) as 시작일자 ,isnull(b.종료일자, @LAST_DATE) as 종료일자 ,isnull(b.보험사구분, '전체') as 보험사구분 ,isnull(b.보험사코드, '00000') as 보험사코드
            ,isnull(case when b.보험사코드 = '00000' then '전체' else (select NM_CODE from SY_HRCODE where CL_CODE = 'IS01' AND CD_CODE = b.보험사코드) end, '전체') as 보험사명
            ,isnull(b.선지급개월, 0) as 선지급개월 ,isnull(b.상품보종, '전체') as 상품보종
            ,isnull(b.초회지급율, 0) as 초회수수료 ,isnull(b.유지지급율, 0) as 유지수수료 ,isnull(b.일반지급율, 0) as 일반수수료
            ,isnull(b.자동차지급율, 0) as 자동차수수료 ,isnull(b.수금지급율, 0) as 수금수수료
            ,a.사업단 본부코드 ,a.사업단명 본부명 ,isnull(a.본부, '') as 지사코드 ,isnull(a.본부명, '') as 지사명 ,isnull(a.지점, '') as 지점코드 ,isnull(a.지점명, '') as 지점명 
			,isnull(a.센터, '') as 센터코드 ,isnull(a.센터명, '') as 센터명
			,isnull(a.팀, '') as 팀코드 ,isnull(a.팀명, '') as 팀명
    from    사원마스터v a (nolock)
            left outer join 지급_수입기준사원지급율 b on a.사원코드 = b.사원코드
    where   a.사업단 = @본부코드
    and     a.본부 like '%' + @지사코드 + '%'
    and     a.지점 like '%' + @지점코드 + '%'
    and     a.센터 like '%' + @팀코드 + '%'
    --and     a.직책명 in ('FC' ,'팀장', '지점장', '본부장')
    and     (@n현재일자 between b.시작일자 and  b.종료일자 or isnull(b.시작일자, '') = '')
    and     a.사원코드 <> '130001'
	--and		a.재직구분 in('재직','위촉')
END
