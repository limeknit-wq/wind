
-- ==================================================
-- Author:		임준용
-- Create date: 2017-11-08
-- Description:	권한에 따른 하위사원 조회

-- select 점포코드, 점포명, 점포분류 from 점포마스터v 
-- select * from 점포마스터v where 점포분류  = '06'
-- 00 : 회사
-- 01 : 사업단
-- 02 : 본부
-- 04 : 지점
-- 05 : 센터
-- 06 : 팀

-- exec P_M사원권한조회_사원 'M000035','사원명',''
-- ==================================================
 CREATE proc [dbo].[P_M사원권한조회_사원]
    @사원코드   varchar(15) = ''
    ,@조회조건1 varchar(10) ='' -- 사원명:사원명기준조회,사원코드:사원코드기준조회
    ,@조회조건2 varchar(15) = ''
as
begin
    set nocount on;

    declare
        @S조직권한코드 varchar(15)
        ,@S점포코드 varchar(15)
        ,@기본점포코드 varchar(15)
        ,@S본부코드 varchar(15) -- 사업단
        ,@S지사코드 varchar(15) -- 본부
        ,@S지점코드 varchar(15)
        ,@S센터코드 varchar(15)
        ,@S팀코드 varchar(15)
        ,@N권한여부 int

    -- 1.사원정보 --------------------------------------------
    select  @S조직권한코드 = 조직권한코드
            ,@S본부코드 = 사업단
            ,@S지사코드 = 본부
            ,@S지점코드 = 지점
            ,@S센터코드 = 센터
            ,@S팀코드 = 팀
    from    사원마스터v (nolock)
    where   사원코드 = @사원코드

    set @기본점포코드 = '0000000000' -- 기본값, 회사코드로 설정

    -- 해당사원 존재여부 체크
    if @@ROWCOUNT = 0
    begin
        raiserror('사원코드가 잘못되었습니다.', 16, 1)
        return
    end

    -- 2.권한설정 --------------------------------------------
    set @N권한여부 = 0

    if @S조직권한코드 = '00' -- 전체권한
    begin
        set @N권한여부 = 1
        set @S점포코드 = @기본점포코드
    end -- End of if

    if @S조직권한코드 = '01' -- 사업단
    begin
        set @N권한여부 = 1
        set @S점포코드 = @S본부코드
    end -- End of if

    if @S조직권한코드 = '02' -- 본부
    begin
        set @N권한여부 = 1
        set @S점포코드 = @S지사코드
    end -- End of if

    if @S조직권한코드 = '04' -- 지점권한
    begin
        set @N권한여부 = 1
        set @S점포코드 = @S지점코드
    end -- End of if

    if @S조직권한코드 = '05' -- 센터권한
    begin
        set @N권한여부 = 1
        set @S점포코드 = @S센터코드
    end -- End of if

    if @S조직권한코드 = '06' -- 팀권한
    begin
        set @N권한여부 = 1
        set @S점포코드 = @S팀코드
    end -- End of if

    if @N권한여부 <> 1
    begin
        set @S점포코드 = case 
                            when isnull(@S팀코드,'') <> '' then @s팀코드
                            when isnull(@S센터코드,'') <> '' then @s센터코드
                            when isnull(@S지점코드,'') <> '' then @s지점코드
                            when isnull(@S지사코드,'') <> '' then @s지사코드
                            when isnull(@S본부코드,'') <> '' then @s본부코드
                            else ''
                         end
        
        set @조회조건1 = '사원코드'
        set @조회조건2 = @사원코드
    end -- End of if

    -- 3.결과생성 -----------------------------------------------------

    if @조회조건1 = '사원코드'
    begin
        select  a.사원코드,a.사원명
                ,사원구분
                ,a.직책코드
                ,a.직책 as 직책명
                ,a.재직구분명 as 재직구분
                ,a.사업단 as 본부
                ,a.사업단명 as 본부명
                ,a.본부 as 지사
                ,a.본부명 as 지사명
                ,a.지점
                ,a.지점명
                ,a.센터
                ,a.센터명
                ,a.팀
                ,a.팀명
                ,a.소속조직명 as 조직
        from    사원마스터v as a (nolock)
        inner join
                   F_ORG_TopDown(@S점포코드) as b
        on        a.직상점포코드 = b.점포코드
        and       b.사용여부 = 'T'
        where   a.사원코드 = @조회조건2
    end
    else
    begin
        select  a.사원코드,a.사원명
                ,사원구분
                ,a.직책코드
                ,a.직책 as 직책명
                ,a.재직구분명 as 재직구분
                ,a.사업단 as 본부
                ,a.사업단명 as 본부명
                ,a.본부 as 지사
                ,a.본부명 as 지사명
                ,a.지점
                ,a.지점명
                ,a.센터
                ,a.센터명
                ,a.팀
                ,a.팀명
                ,a.소속조직명 as 조직
        from    사원마스터v as a
        inner join
                   F_ORG_TopDown(@S점포코드) as b
        on        a.직상점포코드 = b.점포코드
        and       b.사용여부 = 'T'
        where   a.사원명 like '%' + @조회조건2 + '%'
    end
end

