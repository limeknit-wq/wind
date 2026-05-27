/*
  개별 메뉴사용 관리
  ic,kim
  2020.05.14

  P_SY_메뉴사용자검색_등록관리 'Y','MN02020105', 'M410150','1','admin'

  P_SY_메뉴사용자검색_등록관리 'N','MN02020105', 'M410150','1','admin'

  select * from SY_USER_MNU where NO_EMP = 'M210004'


*/
CREATE proc [dbo].[P_SY_메뉴사용자검색_등록관리]
@구분           varchar(1)  -- Y:메뉴추가, N:메뉴삭제
,@메뉴코드      varchar(10) -- 'MN02020105'
,@사원코드      varchar(10)
,@CHK           varchar(1)  -- 체크된거 여부...
,@YN_USE      	NVARCHAR(1)
,@BTN_SAVE    	NVARCHAR(1)
,@BTN_NEW     	NVARCHAR(1)
,@BTN_DEL     	NVARCHAR(1)
,@BTN_VIEW    	NVARCHAR(1)
,@BTN_PRT     	NVARCHAR(1)
,@BTN_EXCEL   	NVARCHAR(1)
,@BTN_YN_01   	NVARCHAR(1)
,@BTN_YN_02   	NVARCHAR(1)
,@BTN_YN_03   	NVARCHAR(1)
,@BTN_YN_04   	NVARCHAR(1)
,@BTN_YN_05   	NVARCHAR(1)
,@BTN_YN_06   	NVARCHAR(1)
,@BTN_YN_07   	NVARCHAR(1)
,@BTN_YN_08   	NVARCHAR(1)
,@BTN_YN_09   	NVARCHAR(1)
,@BTN_YN_10   	NVARCHAR(1)
,@BTN_YN_11   	NVARCHAR(1)
,@BTN_YN_12   	NVARCHAR(1)
,@BTN_YN_13   	NVARCHAR(1)
,@BTN_YN_14   	NVARCHAR(1)
,@BTN_YN_15   	NVARCHAR(1)
,@BTN_YN_16   	NVARCHAR(1)
,@BTN_YN_17   	NVARCHAR(1)
,@BTN_YN_18   	NVARCHAR(1)
,@BTN_YN_19   	NVARCHAR(1)
,@BTN_YN_20   	NVARCHAR(1)
,@등록사원코드  varchar(10)
as
 set nocount on;

  if (@구분 = 'Y' and @CHK = '1')   -- 메뉴추가
  begin

    -- 사용자 개별 메뉴 셋팅해준다.. 
	IF not exists( select '1' from SY_USER_MNU(nolock) where CD_PROGRAM = @메뉴코드 and NO_EMP = @사원코드  ) 
	begin

		insert into SY_USER_MNU(no_emp
							   ,CD_PROGRAM
							   ,REG_NOEMP
							   ,REG_DATE
							   ,EDT_NOEMP
							   ,EDT_DATE
							   ,YN_MNU
							   ,YN_USE   
							   ,BTN_SAVE 
							   ,BTN_NEW  
							   ,BTN_DEL  
							   ,BTN_VIEW 
							   ,BTN_PRT  
							   ,BTN_EXCEL
							   ,BTN_YN_01
							   ,BTN_YN_02
							   ,BTN_YN_03
							   ,BTN_YN_04
							   ,BTN_YN_05
							   ,BTN_YN_06
							   ,BTN_YN_07
							   ,BTN_YN_08
							   ,BTN_YN_09
							   ,BTN_YN_10
							   ,BTN_YN_11
							   ,BTN_YN_12
							   ,BTN_YN_13
							   ,BTN_YN_14
							   ,BTN_YN_15
							   ,BTN_YN_16
							   ,BTN_YN_17
							   ,BTN_YN_18
							   ,BTN_YN_19
							   ,BTN_YN_20
							   )
		select   @사원코드
				,@메뉴코드
				,@등록사원코드
				,GETDATE() 
				,@등록사원코드
				,GETDATE()
				,0
				,@YN_USE   
				,@BTN_SAVE 
				,@BTN_NEW  
				,@BTN_DEL  
				,@BTN_VIEW 
				,@BTN_PRT  
				,@BTN_EXCEL
				,@BTN_YN_01
				,@BTN_YN_02
				,@BTN_YN_03
				,@BTN_YN_04
				,@BTN_YN_05
				,@BTN_YN_06
				,@BTN_YN_07
				,@BTN_YN_08
				,@BTN_YN_09
				,@BTN_YN_10
				,@BTN_YN_11
				,@BTN_YN_12
				,@BTN_YN_13
				,@BTN_YN_14
				,@BTN_YN_15
				,@BTN_YN_16
				,@BTN_YN_17
				,@BTN_YN_18
				,@BTN_YN_19
				,@BTN_YN_20
    end
	else begin  -- 사용가능하게..처리

	   update a 
		   set  YN_MNU    = 0
			   ,YN_USE    = @YN_USE   
			   ,BTN_SAVE  =	@BTN_SAVE 
			   ,BTN_NEW   =	@BTN_NEW  
			   ,BTN_DEL   =	@BTN_DEL  
			   ,BTN_VIEW  =	@BTN_VIEW 
			   ,BTN_PRT   =	@BTN_PRT  
			   ,BTN_EXCEL =	@BTN_EXCEL
			   ,BTN_YN_01 =	@BTN_YN_01
			   ,BTN_YN_02 =	@BTN_YN_02
			   ,BTN_YN_03 =	@BTN_YN_03
			   ,BTN_YN_04 =	@BTN_YN_04
			   ,BTN_YN_05 =	@BTN_YN_05
			   ,BTN_YN_06 =	@BTN_YN_06
			   ,BTN_YN_07 =	@BTN_YN_07
			   ,BTN_YN_08 =	@BTN_YN_08
			   ,BTN_YN_09 =	@BTN_YN_09
			   ,BTN_YN_10 =	@BTN_YN_10
			   ,BTN_YN_11 =	@BTN_YN_11
			   ,BTN_YN_12 =	@BTN_YN_12
			   ,BTN_YN_13 =	@BTN_YN_13
			   ,BTN_YN_14 =	@BTN_YN_14
			   ,BTN_YN_15 =	@BTN_YN_15
			   ,BTN_YN_16 =	@BTN_YN_16
		       ,BTN_YN_17 =	@BTN_YN_17
			   ,BTN_YN_18 =	@BTN_YN_18
			   ,BTN_YN_19 =	@BTN_YN_19
			   ,BTN_YN_20 =	@BTN_YN_20
			   ,EDT_NOEMP = @등록사원코드
			   ,EDT_DATE  = getdate() 
		   from SY_USER_MNU a
		 where CD_PROGRAM = @메뉴코드 and NO_EMP = @사원코드 

	end

  end

  if (@구분 = 'N' and @CHK = '1' )   -- 메뉴삭제
  begin

    -- 사용자 개별 메뉴 셋팅해준다.. 
	IF exists( select '1' from SY_USER_MNU(nolock) where CD_PROGRAM = @메뉴코드 and NO_EMP = @사원코드  ) 
	begin 
	    update a 
		   set  YN_MNU    = 1
			   ,YN_USE    = 0
			   ,BTN_SAVE  =	0
			   ,BTN_NEW   =	0
			   ,BTN_DEL   =	0
			   ,BTN_VIEW  =	0
			   ,BTN_PRT   =	0
			   ,BTN_EXCEL =	0
			   ,BTN_YN_01 =	0
			   ,BTN_YN_02 =	0
			   ,BTN_YN_03 =	0
			   ,BTN_YN_04 =	0
			   ,BTN_YN_05 =	0
			   ,BTN_YN_06 =	0
			   ,BTN_YN_07 =	0
			   ,BTN_YN_08 =	0
			   ,BTN_YN_09 =	0
			   ,BTN_YN_10 =	0
			   ,BTN_YN_11 =	0
			   ,BTN_YN_12 =	0
			   ,BTN_YN_13 =	0
			   ,BTN_YN_14 =	0
			   ,BTN_YN_15 =	0
			   ,BTN_YN_16 =	0
			   ,BTN_YN_17 =	0
			   ,BTN_YN_18 =	0
			   ,BTN_YN_19 =	0
			   ,BTN_YN_20 =	0
			   ,EDT_NOEMP = @등록사원코드
			   ,EDT_DATE  = getdate()
		   from SY_USER_MNU a
		 where CD_PROGRAM = @메뉴코드 and NO_EMP = @사원코드 
    end
	else begin  -- 해당메뉴 사용불가로 등록

	    insert into SY_USER_MNU(no_emp
							   ,CD_PROGRAM
							   ,REG_NOEMP
							   ,REG_DATE
							   ,EDT_NOEMP
							   ,EDT_DATE
							   ,YN_MNU
							   ,YN_USE   
							   ,BTN_SAVE 
							   ,BTN_NEW  
							   ,BTN_DEL  
							   ,BTN_VIEW 
							   ,BTN_PRT  
							   ,BTN_EXCEL
							   ,BTN_YN_01
							   ,BTN_YN_02
							   ,BTN_YN_03
							   ,BTN_YN_04
							   ,BTN_YN_05
							   ,BTN_YN_06
							   ,BTN_YN_07
							   ,BTN_YN_08
							   ,BTN_YN_09
							   ,BTN_YN_10
							   ,BTN_YN_11
							   ,BTN_YN_12
							   ,BTN_YN_13
							   ,BTN_YN_14
							   ,BTN_YN_15
							   ,BTN_YN_16
							   ,BTN_YN_17
							   ,BTN_YN_18
							   ,BTN_YN_19
							   ,BTN_YN_20
							   )
		select  @사원코드
			   ,@메뉴코드
			   ,@등록사원코드
			   ,GETDATE()
			   ,@등록사원코드
			   ,GETDATE()
			   ,1
			   ,0
			   ,0
			   ,0
			   ,0
			   ,0
			   ,0
			   ,0
			   ,0
			   ,0
			   ,0
			   ,0
			   ,0
			   ,0
			   ,0
			   ,0
			   ,0
			   ,0
			   ,0
			   ,0
			   ,0
			   ,0
			   ,0
			   ,0
			   ,0
			   ,0
			   ,0
			   ,0
	end

  end
