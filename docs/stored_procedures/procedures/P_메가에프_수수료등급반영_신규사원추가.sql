

-- 신전산 MegaNet 반영 완료

-- =============================================
-- Author:	임준용
-- Create date: 2018.01.23
-- Description: 

-- exec P_메가에프_수수료등급반영_신규사원추가 '201801','130001'
-- =============================================
CREATE PROCEDURE [dbo].[P_메가에프_수수료등급반영_신규사원추가]
(
    @업적년월 varchar(10) = ''
    ,@등록자  varchar(20) = ''
)
AS
BEGIN
	SET NOCOUNT ON;

    declare
        @MSG varchar(150)
        
    set @업적년월 = left(@업적년월,6)

    if exists(select 'X' from 메가에프_마감마스터 (nolock) where 업적년월 = @업적년월 and 수수료등급마감 = 'T')
    begin
        set @MSG = '해당 업적년월['+@업적년월+']은 이미 마감되었습니다.'
        Raiserror(@MSG,16, 1, '', '', '')
        return
    end
    
    if not exists(select 'X' from 메가에프_수수료등급반영 (nolock) where 업적년월 = @업적년월)
    begin
        set @MSG = '해당 업적년월['+@업적년월+']에 등록된 데이터가 없습니다, 먼저 전월복사를 해주시기바랍니다.'
        Raiserror(@MSG,16, 1, '', '', '')
        return
    end

    -- 1. 대상사원 산출 ------------------------------------------------------
    select  사원코드
            ,'N' as 가동여부
            ,case when left(입사일자,6) = @업적년월 then 'Y' else 'N' end as 당월입사여부
    into    #TMP_대상사원
    from    사원마스터v (nolock)
    -- where   isnull(본부코드,'') like @본부코드
    where   사업단 = '0000004683' -- 메가에프 조직코드
    and     재직여부 in('위촉','재직')
	

    -- 2. 등급이 등록된 사원 삭제  ------------------------------------------
    delete  a
    from    #TMP_대상사원 as a
    inner join
            메가에프_수수료등급반영 as b (nolock)
    on      a.사원코드 = b.사원코드
    where   b.업적년월 = @업적년월

    -- 에러 : 데이터가 없는 경우
    if (select count(*) from #TMP_대상사원) = 0
    begin
        set @MSG = '신규사원이 없습니다.'
        Raiserror(@MSG,16, 1, '', '', '')
        return
    end

    -- 3. 가동여부 확인, 당월 모집사원 업적이 있는 경우 ----------------------
    -- 본사데이터 확인
    update  a
    set     a.가동여부 = 'Y'
    from    #TMP_대상사원 as a
    inner join
            계약마스터2v as b (nolock)
    on      a.사원코드 = b.모집사원코드
    where   left(b.계약일자,6) = @업적년월
    and     b.계약상태 = 'C01'

    -- 사업단데이터 확인
    update  a
    set     a.가동여부 = 'Y'
    from    #TMP_대상사원 as a
    inner join
            계약마스터_GA_2v as b (nolock)
    on      a.사원코드 = b.모집사원코드
    where   left(b.계약일자,6) = @업적년월
    and     b.계약상태 = 'C01'
    and     a.가동여부 <> 'Y'

    -- 3. 결과등록  ---------------------------------------------------
    /*
        select * from 공용코드 (nolock) where 대표코드 = '06003'
        01	가동
        02	미가동
        03	신입가동
        04	신입미가동
    */
    insert into 메가에프_수수료등급반영(
       업적년월,사원코드,등록여부,가동여부,등록사원코드
    )
    select  @업적년월 as 업적년월
            ,사원코드
            ,'F' as 등록여부
            ,case 당월입사여부
                when 'Y' then (case when 가동여부 = 'Y' then '03' else '04' end)
                else (case when 가동여부 = 'Y' then '01' else '02' end)
            end as 가동여부
			,@등록자
    from    #TMP_대상사원
END