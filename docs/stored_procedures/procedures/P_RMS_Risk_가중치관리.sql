-- =============================================
-- Author:		IC,Kim
-- Create date: 2017.12.10
-- Description:	RMS가중치설정 조회 및 처리
/*
	exec P_RMS_가중치설정 'cs'
	exec P_RMS_가중치설정 's', 'RM001'
*/
-- =============================================
CREATE PROCEDURE [dbo].[P_RMS_Risk_가중치관리](
	@구분				varchar(2)	= 's'
	, @CL_CODE			varchar(10)	= ''
	, @CD_CODE			varchar(10)	= ''
	, @NM_CODE			varchar(40)	= ''
	, @STR_RELATION1	varchar(60)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	select @CL_CODE = case when @CL_CODE = '' then 'MRM' else @CL_CODE end

	if @구분 = 'cs'
	begin
		select	'' as CL_CODE, '' as CD_CODE, '- 전체 -' as NM_CODE, '' as STR_RELATION1

		union all

		select	CL_CODE, CD_CODE, NM_CODE, STR_RELATION1
		from	SY_HRCODE (nolock)
		where	CL_CODE like 'MRM%'
		and		CL_CODE not in ('MRM010')
		and		CD_CODE = '*'
		and		YN_USE = 'T'
		order by CL_CODE, CD_CODE
	end -- end of if @구분 : 'cs'

	if @구분 = 's'
	begin
		select	CL_CODE, CD_CODE, NM_CODE, STR_RELATION1, (select nm_code from SY_HRCODE where cl_code = a.cl_Code and cd_code ='*') as subject
		from	SY_HRCODE a (nolock)
		where	CL_CODE like @CL_CODE + '%'
		and		CL_CODE not in ('MRM010')
		and		CD_CODE not in ('*')
		and		YN_USE = 'T'
		order by CL_CODE, CD_CODE
	end

	if @구분 = 'i'
	begin
		update	a
		set		NM_CODE			= @NM_CODE
		,		STR_RELATION1	= @STR_RELATION1
		from	SY_HRCODE as a
		where	CL_CODE			= @CL_CODE
		and		CD_CODE			= @CD_CODE

		if @@ROWCOUNT = 0
		begin
			insert into SY_HRCODE(CL_CODE, CD_CODE, NM_CODE, YN_USE, STR_RELATION1)
			values (@CL_CODE, @CD_CODE, @NM_CODE, 'T', @STR_RELATION1)
		end
	end

	if @구분 = 'd'
	begin
		delete	a
		from	SY_HRCODE as a
		where	CL_CODE	= @CL_CODE
		and		CD_CODE	= @CD_CODE
	end
END
