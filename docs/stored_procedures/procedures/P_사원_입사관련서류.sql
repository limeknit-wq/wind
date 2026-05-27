-- =============================================
-- Author:		김정기
-- Create date: 2019.10.15
-- Description:	사원 입사서류 관리

--	exec P_사원_입사관련서류 's','','1'
--	select * from 사원_입사관련서류
--	exec P_사원_입사관련서류 'i','000493','102','1','admin'
-- =============================================
CREATE PROCEDURE [dbo].[P_사원_입사관련서류]
	@구분				VARCHAR(1) = 'S'
	,@사원코드			VARCHAR(10)= ''
	,@서류구분			VARCHAR(1) = ''
	,@입사서류코드		VARCHAR(3) = ''
	,@제출여부			VARCHAR(1) = ''
	,@등록사원코드		VARCHAR(10)= ''
AS
BEGIN

	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	if @구분 = 's' 
	BEGIN
		
		select	@사원코드 AS 사원코드
				, a.CD_CODE AS 입사서류코드
				, a.nm_code AS 입사서류명
				, isnull(b.제출여부,'0') AS 제출여부
				, STR_RELATION1 AS 서류구분
		from	sy_hrcode a  
		left outer join 사원_입사관련서류 b on a.CD_CODE = b.입사서류코드 and b.사원코드 = @사원코드
		where	a.CL_CODE = 'HU46'
		and		a.yn_use = 'T'
		and		STR_RELATION1 = @서류구분
		and		a.CD_CODE <> '*'
		order by NO_SORT

	END

	if @구분 = 'i' and exists(select 'x' from 사원_입사관련서류 where 사원코드 = @사원코드 and 입사서류코드 = @입사서류코드)
	BEGIN
		set @구분 = 'u'
	END

	if @구분 = 'i'
	BEGIN
		INSERT INTO 사원_입사관련서류(사원코드, 입사서류코드, 제출여부 , 등록사원코드 )
		SELECT @사원코드 , @입사서류코드, @제출여부 , @등록사원코드
	END

	if @구분 = 'u'
    BEGIN
		update	a
		set		제출여부 = @제출여부 
		from	사원_입사관련서류 as a
		where	사원코드 = @사원코드 
		and		입사서류코드 = @입사서류코드
	END

	-- 공통코드처럼 가져오기...
	if @구분 = 'c'   
	BEGIN
		select '' 사원코드, a.CD_CODE 입사서류코드, a.nm_code 위촉서류명, 0 제출여부, STR_RELATION1 서류구분
		from sy_hrcode a   
		where  a.CL_CODE = 'HU46'
		and a.yn_use = 'T'
		and a.CD_CODE <> '*'
		and a.STR_RELATION1 =  @사원코드  -- 1,2
		order by NO_SORT
	END
    
	/*
	
	create table dbo.사원_입사관련서류(
		사원코드         varchar(10) not null,
		입사서류코드     varchar(3) not null,              -- hu46
		제출여부         varchar(1) not null default '0',  -- 0,1 : 체크박스.
		 
		등록사원코드     varchar(10) not NULL default 'admin',
		등록일자         datetime  not NULL default getdate(),
		수정사원코드     varchar (10) NULL,
		수정일자         datetime  NULL,
		primary key(사원코드, 입사서류코드)
	)
	
	*/

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
