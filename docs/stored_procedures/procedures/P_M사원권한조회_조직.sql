
-- ==================================================
-- Author:		임준용
-- Create date: 2017-11-07
-- Description:	권한에 따른 조직 조회 - 코드,명칭 형태(combo)

-- select 점포코드, 점포명, 점포분류 from 점포마스터v 
-- select * from 점포마스터v where 점포분류  = '06'
  -- 00 : 회사
  -- 01 : 사업단
  -- 02 : 본부
  -- 04 : 지점
  -- 05 : 센터
  -- 06 : 팀

-- select 점포코드, 점포명, 점포분류 from 점포마스터v where 점포분류 ='02'
-- select 점포코드, 점포명, 점포분류 from 점포마스터v where 직상점포코드 ='0000000001'  -- 직상점포코드를 이용해 하위조직 조회

-- exec P_M사원권한조회_조직 '본부','admin',''
-- exec P_M사원권한조회_조직 '지사','admin','0000000002'
-- exec P_M사원권한조회_조직 '지점','admin','0000000102'
-- exec P_M사원권한조회_조직 '팀','admin','0000000466'

-- exec P_M사원권한조회_조직 '본부','M820388',''
-- exec P_M사원권한조회_조직 '지사','M820388',''
-- exec P_M사원권한조회_조직 '지점','M820388',''
-- exec P_M사원권한조회_조직 '센터','M820388',''
-- exec P_M사원권한조회_조직 '팀','M820388',''
-- ==================================================
 CREATE proc [dbo].[P_M사원권한조회_조직]
    @구분			  varchar(10) =''
    ,@사원코드		  varchar(15) = ''
    ,@점포코드		  varchar(15) = ''
as
begin
    set nocount on;

	declare
		@S조직권한코드 varchar(15)
		--,@S점포코드 varchar(20)
        ,@기본점포코드 varchar(15)
		,@S본부코드 varchar(15) -- 사업단
		,@S지사코드 varchar(15) -- 본부
		,@S지점코드 varchar(15)
        ,@S센터코드 varchar(15)
		,@S팀코드 varchar(15)
		,@N권한여부 int
		,@S현재년월 varchar(6)

	create table #tmp_결과(
        코드       varchar(15)
        ,명칭      varchar(100)
        ,사용여부  varchar(2)
    )

    set @기본점포코드 = '0000000000' -- 기본값, 회사코드로 설정
    set @S현재년월 = convert(varchar(6),getdate(),112)

	if @구분 not in('본부','지사','지점','센터','팀')
	begin
		return
	end

    if @점포코드 = @기본점포코드 and @구분 <> '본부'
    begin
        set @점포코드 =''
    end
	
	-- 1.사원정보 --------------------------------------------
	select	@S조직권한코드 = 조직권한코드
			--,@S점포코드 = 점포코드
			,@S본부코드 = 사업단
			,@S지사코드 = 본부
			,@S지점코드 = 지점
            ,@S센터코드 = 센터
			,@S팀코드 = 팀
	from	사원마스터v (nolock)
	where 사원코드 = @사원코드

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
		set @점포코드 = case @구분 when '본부' then @기본점포코드 else @점포코드 end
    end -- End of if

	if @S조직권한코드 = '01' -- 사업단권한
    begin
		set @N권한여부 = case when @구분 in('지사','지점','센터','팀') then 1 else 0 end
		set @점포코드 = case when @구분 = '본부' then @S본부코드 else @점포코드 end
    end -- End of if

    if @S조직권한코드 = '02' -- 본부권한
    begin
		set @N권한여부 = case when @구분 in('지점','센터','팀') then 1 else 0 end
		set @점포코드 = case @구분
									when '본부' then @S본부코드
									when '지사' then @S지사코드
									else @점포코드
								end
    end -- End of if

    if @S조직권한코드 = '04' -- 지점권한
    begin
		set @N권한여부 = case when @구분 in('센터','팀') then 1 else 0 end
		set @점포코드 = case @구분
									when '본부' then @S본부코드
									when '지사' then @S지사코드
									when '지점' then @S지점코드
									else @점포코드
								end
    end -- End of if

    if @S조직권한코드 = '05' -- 센터(팀)권한
    begin
		set @N권한여부 = case when @구분 = '팀' then 1 else 0 end
		set @점포코드 = case @구분
									when '본부' then @S본부코드
									when '지사' then @S지사코드
									when '지점' then @S지점코드
                                    when '센터' then @S센터코드
									else @점포코드
								end
    end -- End of if

	if @N권한여부 = 1
	begin
		if @구분 = '본부'
		begin
			insert into #tmp_결과(코드,명칭,사용여부)
			select		점포코드 as 코드 ,점포명 as 명칭, 사용여부
			from		점포마스터v (nolock)
			where	직상점포코드 = @점포코드
			--and		convert(varchar(8),getDate(),112) between 개설일자 and 폐쇄일자
			and		@S현재년월 between 시작년월 and 종료년월
			order by 1
		end
		else
		begin
			insert into #tmp_결과(코드,명칭,사용여부)
			select		점포코드 as 코드 ,점포명 as 명칭, 사용여부
			from		점포마스터v (nolock)
			where	직상점포코드 = @점포코드
			--and		convert(varchar(8),getDate(),112) between 개설일자 and 폐쇄일자
            and		@S현재년월 between 시작년월 and 종료년월
			order by 명칭
		end
	end
	else
	begin
		set @점포코드 = case @구분
							when '본부' then @S본부코드
							when '지사' then @S지사코드
							when '지점' then @S지점코드
                            when '센터' then @S센터코드
							when '팀' then @S팀코드
							else ''
						end
		
		insert into #tmp_결과(코드,명칭,사용여부)
		select		점포코드 as 코드 ,점포명 as 명칭, 사용여부
		from		점포마스터v (nolock)
		where	점포코드 = @점포코드
		--and		convert(varchar(8),getDate(),112) between 개설일자 and 폐쇄일자
        and		@S현재년월 between 시작년월 and 종료년월
	end -- End of if-else

    -- 3. 종료조직삭제 ----------------------------------------------------


	-- 결과 ----------------------------------------------------------
    select  case when @구분 = '본부' then @기본점포코드 else '' end as 코드
            ,'전체' as 명칭
    into    #TMP_최종
	where	@N권한여부 = 1
	union all
	select  코드,명칭
	from    #tmp_결과
    where   사용여부 = 'T'
    and     코드 <> @기본점포코드

    -- 2020-07-22 메가기준, 실재 하위조직이 없는 경우 처리
    if @@ROWCOUNT = 0
    begin
        select  '' as 코드 ,'' as 명칭
    end
    else
    begin
        select * from #TMP_최종
    end -- End of if-else
end
