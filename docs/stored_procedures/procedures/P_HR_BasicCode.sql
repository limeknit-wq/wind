

-- =============================================
-- Author:		손혜진
-- Create date: 2016.01.29
-- Description:	공용코드
-- exec P_HR_BasicCode 's1','','','',''
-- =============================================

-- exec P_HR_BasicCode 's1',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL


CREATE PROCEDURE [dbo].[P_HR_BasicCode]
(	
	 @gbn				varchar(2)		= ''	-- 구분		Insert, Update = u, Select = s1(분류), s2(상세) , Delete = d1(전체), d2(상세)
	,@CAT				varchar(5)		= ''	-- 카테고리
	,@CL_CODE			nvarchar(10)	= ''	-- 대표코드  
	,@CD_CODE			nvarchar(10)	= ''	-- 상세코드
	,@NM_CODE			nvarchar(40)	= ''	-- 코드명칭
	,@NM_REMARK			nvarchar(200)	= ''	-- 비고
	,@YN_USE			nvarchar(1)		= ''	-- 사용구분
	,@STR_RELATION1		nvarchar(60)	= ''	-- 문자관계
	,@STR_RELATION2		nvarchar(60)	= '' 
	,@STR_RELATION3		nvarchar(60)	= ''
	,@STR_RELATION4		nvarchar(60)	= ''
	,@STR_RELATION5		nvarchar(60)	= ''
	,@STR_RELATION6		nvarchar(60)	= ''
	,@NUM_RELATION1		numeric(18)		= 0	-- 숫자관계
	,@NUM_RELATION2		numeric(18)		= 0
	,@NUM_RELATION3		numeric(18)		= 0
	,@NUM_RELATION4		numeric(18)		= 0
	,@YN_SYSTEM			nvarchar(1)		= ''
	,@NO_SORT			int				= 0		-- 정렬순서
	,@NO_REGIST			nvarchar(10)	= ''	-- 등록자
	,@NO_MODIST			nvarchar(10)	= ''	-- 수정자
)
AS
BEGIN

--	SET NOCOUNT ON;
   
    --- FSP  Parameter 미지정시... 처리용.. (시작)    
	SET @CAT	 = ISNULL(@CAT	  ,'')
	SET @CL_CODE = ISNULL(@CL_CODE,'')
	SET @CD_CODE = ISNULL(@CD_CODE,'')
	SET @NM_CODE = ISNULL(@NM_CODE,'')
    --- FSP  Parameter 미지정시... 처리용.. (끝)

	   
	-- 입력, 수정 ---------------------------------------------------------------------------------
	 /*select	NM_CODE, NM_REMARK, YN_USE
				, STR_RELATION1, STR_RELATION2, STR_RELATION3, STR_RELATION4, STR_RELATION5, STR_RELATION6
				, NUM_RELATION1, NUM_RELATION2, NUM_RELATION3, NUM_RELATION4
				, YN_SYSTEM, NO_SORT, NO_MODIST
		from	SY_HRCODE
		where	CL_CODE = 'HU01' and CD_CODE = '1'*/

	if @gbn = 'u'

	begin
		update	SY_HRCODE
		   set	NM_CODE			= @NM_CODE
				,NM_REMARK		= @NM_REMARK
				,YN_USE			= @YN_USE
				,STR_RELATION1	= @STR_RELATION1
				,STR_RELATION2	= @STR_RELATION2
				,STR_RELATION3	= @STR_RELATION3
				,STR_RELATION4	= @STR_RELATION4
				,STR_RELATION5	= @STR_RELATION5
				,STR_RELATION6	= @STR_RELATION6
				,NUM_RELATION1	= @NUM_RELATION1
				,NUM_RELATION2	= @NUM_RELATION2
				,NUM_RELATION3	= @NUM_RELATION3
				,NUM_RELATION4	= @NUM_RELATION4
				,YN_SYSTEM		= @YN_SYSTEM
				,NO_SORT		= @NO_SORT
				,NO_MODIST		= @NO_MODIST
		where CL_CODE = @CL_CODE
		  and CD_CODE = @CD_CODE

		if @@Rowcount = 0
		begin
			insert into	SY_HRCODE (CL_CODE, CD_CODE, NM_CODE, NM_REMARK, YN_USE
									, STR_RELATION1, STR_RELATION2, STR_RELATION3, STR_RELATION4, STR_RELATION5, STR_RELATION6
									, NUM_RELATION1, NUM_RELATION2, NUM_RELATION3, NUM_RELATION4
									, YN_SYSTEM, NO_SORT, NO_REGIST, NO_MODIST)
			values (@CL_CODE, @CD_CODE, @NM_CODE,@NM_REMARK ,@YN_USE
					, @STR_RELATION1 ,@STR_RELATION2, @STR_RELATION3, @STR_RELATION4, @STR_RELATION5, @STR_RELATION6	
					, @NUM_RELATION1, @NUM_RELATION2, @NUM_RELATION3, @NUM_RELATION4
					, @YN_SYSTEM, @NO_SORT, @NO_REGIST, @NO_MODIST)		
		end
	end

	-- 분류검색 -----------------------------------------------------------------------------
	if @gbn = 's1' 
	begin
	    
		select	CL_CODE, CD_CODE, NM_CODE, (case when YN_USE = 'T' then 1 else 0 end) AS YN_USE, STR_RELATION1, STR_RELATION2, STR_RELATION3, STR_RELATION4, STR_RELATION5, STR_RELATION6
				, NUM_RELATION1, NUM_RELATION2, NUM_RELATION3, NUM_RELATION4, NM_REMARK
	      from	SY_HRCODE
		 where  CL_CODE like @CAT + '%'
		 and	CL_CODE like @CL_CODE + '%'
		 and	NM_CODE like @NM_CODE + '%'
		 and	CD_CODE = '*'

	end	
	
	-- 상세 검색----------------------------------------------------------------------------------------
	if @gbn = 's2'
	begin
		select	CD_CODE, NM_CODE, NO_SORT, YN_USE, STR_RELATION1, STR_RELATION2, STR_RELATION3, STR_RELATION4, STR_RELATION5, STR_RELATION6
				, NUM_RELATION1, NUM_RELATION2, NUM_RELATION3, NUM_RELATION4, NM_REMARK
	      from	SY_HRCODE
		 where	CL_CODE = @CL_CODE and CD_CODE <> '*'
	end
	

	-- 전체 삭제 ---------------------------------------------------------------------------------------------
	-- select * from	 SY_HRCODE where CD_CODE ='HU'
	
	if @gbn = 'd1'
	begin
		delete	SY_HRCODE
		 where	CL_CODE = @CL_CODE
	end

	-- 상세 삭제 ---------------------------------------------------------------------------------------------
	-- select * from	 SY_HRCODE where CL_CODE = 'HU01' and CD_CODE = '1'
	if @gbn = 'd2'
	begin
		delete	SY_HRCODE
		 where	CL_CODE = @CL_CODE
		   and	CD_CODE = @CD_CODE
	end
	
  
END



