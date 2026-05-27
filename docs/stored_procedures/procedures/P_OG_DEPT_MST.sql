 
/********************************************************************************
* PROCEDURE Name:  P_OG_DEPT_MST
* author        :  IC,KIM
* version       :  1.0
* Created       :  2016.01.19
* Modify        :  
* Overview      :  신규조직등록하는 로직...
* INPUT         :  
* USED          :  
* Ex)           :  
* COMMENTS		:
*******************************************************************************/
-- exec P_OG_DEPT_MST 'i','','test','','','','',4,'0000000278','',0,0,0,'00','20160101','99991231','tttt'
-- 
/*
select * from OG_DEPT_MST order by cd_dept desc

select * from OG_DEPT_MST where nm_dept ='aaa'  -- order by cd_dept desc


select * from OG_DEPT_mst where cd_dept in ('0000001873','0000000905','0000001879','0000001880')
select * from OG_DEPT_HIS where cd_dept04 in ('0000001873','0000000905','0000001879','0000001880')
 


 select * from OG_DEPT_mst where cd_dept in ('0000000905')
 select * from OG_DEPT_his where cd_dept04 in ('0000000905')

 select
 update a set
  CD_DEPT00 = b.CD_DEPT00,
        CD_DEPT01 = b.CD_DEPT01,
		CD_DEPT02 = b.CD_DEPT02,
		CD_DEPT03 = b.CD_DEPT03,
		CD_DEPT04 = b.CD_DEPT04
   from OG_DEPT_mst a, OG_DEPT_his b
     where a.cd_dept in ('0000000905') 
	   and a.CD_DEPT = b.CD_DEPT04

*/

 
CREATE PROCEDURE [dbo].[P_OG_DEPT_MST]
	 @GBN			          varchar(1)	= 'i'
	,@CD_DEPT				  nvarchar(10)  = ''    -- 조직코드 	
	,@NM_DEPT                 nvarchar(50)  = ''    -- 조직명
	,@NM_DEPT_S               nvarchar(20)  = ''    -- 조직명(약어)
	,@NM_DEPT_ENG             nvarchar(50)  = ''    -- 조직명(영어)
	,@GBN_DEPT                nvarchar(2)  = ''     -- 조직구분,  공통코드 select * from sy_hrcode where cl_code ='OG26' and cd_code <> '*'
	,@NO_LEVEL                nvarchar(10)  = ''    -- 조직레벨
	,@NO_TREELVL              int =0                -- 트리레벨
	,@CD_DIVISION             nvarchar(10)  = ''    -- 상위조직코드
	,@CD_REGION               nvarchar(10)  = ''    -- 지역코드
	,@NO_LVLSEQ               int =0                -- 레벨순서
	,@NO_SORT                 int =0                -- 순서1
	,@NO_SORT2                int =0                -- 순서2
	,@CD_COMPANY              nvarchar(10)  = ''    -- 사업단(정산단위)코드
	,@DT_FROM                 nvarchar(6)  = ''     -- 시작년월
	,@DT_TO                   nvarchar(6)  = ''     -- 폐쇄년월
	,@DT_CHANGE               nvarchar(8)  = ''     -- 개편일자.
	,@NM_REMARK               nvarchar(30)  = ''    -- 개편사유
	--,@YN_FOREIGN              nvarchar(1)  = ''     -- 외국인여부 
	,@CD_DEPT_GR              nvarchar(10)  = ''    -- 조직
	,@CD_COSTCT               nvarchar(10)  = ''    -- 조직
	,@CD_SEC                  nvarchar(10)  = ''    -- ..코드
	,@CD_ACC                  nvarchar(10)  = ''    -- ..코드
	,@YN_USE                  nvarchar(1)  = ''     -- 조직사용여부
	,@YN_VIEW                 nvarchar(1)  = ''    -- 조직view 여부 
	,@NO_REGIST               nvarchar(10)  = ''    -- 등록자
	--,@DT_REGIST               nvarchar(10)  = ''    -- 등록일자
	,@NO_MODIFY               nvarchar(10)  = ''    -- 수정자
	--,@DT_MODIFY               nvarchar(10)  = ''    -- 수정일자
AS

BEGIN

 declare @CD_DEPT00               nvarchar(10)=''             
		,@CD_DEPT01				  nvarchar(10)=''
		,@CD_DEPT02				  nvarchar(10)=''
		,@CD_DEPT03				  nvarchar(10)=''
		,@CD_DEPT04				  nvarchar(10)=''
		,@CD_DEPT05				  nvarchar(10)=''
		,@CD_DEPT06				  nvarchar(10)=''
		,@CD_DEPT07				  nvarchar(10)=''
		,@CD_DEPT08				  nvarchar(10)=''
		,@CD_DEPT09				  nvarchar(10)=''
		,@CD_DEPT10				  nvarchar(10)=''
		,@CD_DEPT_TEMP            nvarchar(10) = ''  -- 임시, 조직코드 

 if isnull(@NO_REGIST,'') ='' set @NO_REGIST = 'admin'
 if isnull(@NO_MODIFY,'') ='' set @NO_MODIFY = 'admin'


  if @GBN in ('i','u')
  begin 
    -- 조직코드있으면 수정먼저 
	update OG_DEPT_MST 
	   set 
	    NM_DEPT      = @NM_DEPT
	   ,NM_DEPT_S    = @NM_DEPT_S
	   ,NM_DEPT_ENG  = @NM_DEPT_ENG
	   ,GBN_DEPT     = @GBN_DEPT
	   ,NO_LEVEL     = @NO_LEVEL
	   ,NO_TREELVL   = @NO_TREELVL
	   -- ,CD_DIVISION  = @CD_DIVISION  : 상위조직코드 변경은, 조직변경에 해당..그래서, 별도 이력을 쌓아야함.
	   ,CD_REGION    = @CD_REGION
	   ,NO_LVLSEQ    = @NO_LVLSEQ
	   ,NO_SORT      = @NO_SORT
	   ,NO_SORT2     = @NO_SORT2
	   ,CD_COMPANY   = @CD_COMPANY
	   --,DT_FROM      = @DT_FROM
	   --,DT_TO        = @DT_TO
	   --,DT_CHANGE    = @DT_CHANGE
	   ,NM_REMARK    = @NM_REMARK
	   --,YN_FOREIGN   = @YN_FOREIGN
	   ,CD_DEPT_GR   = @CD_DEPT_GR
	   ,CD_COSTCT    = @CD_COSTCT
	   ,CD_SEC       = @CD_SEC
	   ,CD_ACC       = @CD_ACC
	   ,YN_USE       = @YN_USE
	   ,YN_VIEW      = @YN_VIEW	   
	  /* ,CD_DEPT00    = @CD_DEPT00
	   ,CD_DEPT01    = @CD_DEPT01
	   ,CD_DEPT02    = @CD_DEPT02
	   ,CD_DEPT03    = @CD_DEPT03
	   ,CD_DEPT04    = @CD_DEPT04
	   ,CD_DEPT05    = @CD_DEPT05
	   ,CD_DEPT06    = @CD_DEPT06
	   ,CD_DEPT07    = @CD_DEPT07
	   ,CD_DEPT08    = @CD_DEPT08
	   ,CD_DEPT09    = @CD_DEPT09
	   ,CD_DEPT10    = @CD_DEPT10
	   */
	   ,NO_REGIST    = @NO_REGIST
	   --,DT_REGIST    = @DT_REGIST
	   ,NO_MODIFY    = @NO_MODIFY
	   ,DT_MODIFY    = getdate()
   where CD_DEPT = @CD_DEPT

   if @@ROWCOUNT = 0 -- 신규등록 ==============================================================================================================
   begin
        select @CD_DEPT = MAX(CD_DEPT)+1 from OG_DEPT_MST  
        select @CD_DEPT = REPLICATE('0', 10 - LEN(@CD_DEPT)) +@CD_DEPT
				  					 
		 -- 상위조직코드 찾기.. 
		       if not Exists(select 'x' from OG_DEPT_MST where CD_DEPT =  @CD_DIVISION ) 
			   begin
   				  Raiserror(' 상위 조직이 없습니다....',16, 1, '', '', '')
				  return
				end
			
			     set @CD_DEPT_TEMP = @CD_DEPT 
				 select
				      @CD_DEPT00=isnull(CD_DEPT00,''),
					  @CD_DEPT01=isnull(CD_DEPT01,''),
					  @CD_DEPT02=isnull(CD_DEPT02,''),
					  @CD_DEPT03=isnull(CD_DEPT03,''),
					  @CD_DEPT04=isnull(CD_DEPT04,''),
					  @CD_DEPT05=isnull(CD_DEPT05,''),
					  @CD_DEPT06=isnull(CD_DEPT06,''),
					  @CD_DEPT07=isnull(CD_DEPT07,''),
					  @CD_DEPT08=isnull(CD_DEPT08,''),
					  @CD_DEPT09=isnull(CD_DEPT09,''),
					  @CD_DEPT10=isnull(CD_DEPT10,'')
				from OG_DEPT_MST where CD_DEPT = @CD_DIVISION -- 상위코드로... 
                
				if  @CD_DEPT01 = '' select @CD_DEPT01 = @CD_DEPT_TEMP, @CD_DEPT_TEMP = ''   -- 회사,바로 아래..
				if (@CD_DEPT02 = '' and @CD_DEPT_TEMP <> '') select @CD_DEPT02 = @CD_DEPT_TEMP, @CD_DEPT_TEMP = ''  
				if (@CD_DEPT03 = '' and @CD_DEPT_TEMP <> '') select @CD_DEPT03 = @CD_DEPT_TEMP, @CD_DEPT_TEMP = ''  
				if (@CD_DEPT04 = '' and @CD_DEPT_TEMP <> '') select @CD_DEPT04 = @CD_DEPT_TEMP, @CD_DEPT_TEMP = ''  
				if (@CD_DEPT05 = '' and @CD_DEPT_TEMP <> '') select @CD_DEPT05 = @CD_DEPT_TEMP, @CD_DEPT_TEMP = ''  
				if (@CD_DEPT06 = '' and @CD_DEPT_TEMP <> '') select @CD_DEPT06 = @CD_DEPT_TEMP, @CD_DEPT_TEMP = ''  
				if (@CD_DEPT07 = '' and @CD_DEPT_TEMP <> '') select @CD_DEPT07 = @CD_DEPT_TEMP, @CD_DEPT_TEMP = ''  
				if (@CD_DEPT08 = '' and @CD_DEPT_TEMP <> '') select @CD_DEPT08 = @CD_DEPT_TEMP, @CD_DEPT_TEMP = ''  
				if (@CD_DEPT09 = '' and @CD_DEPT_TEMP <> '') select @CD_DEPT09 = @CD_DEPT_TEMP, @CD_DEPT_TEMP = ''  
				if (@CD_DEPT10 = '' and @CD_DEPT_TEMP <> '') select @CD_DEPT10 = @CD_DEPT_TEMP, @CD_DEPT_TEMP = ''  


   BEGIN TRAN
		--//// 조직기본테이블에 등록...		
        insert into OG_DEPT_MST(
	               CD_DEPT
	               ,NM_DEPT
	               ,NM_DEPT_S
	               ,NM_DEPT_ENG
	               ,GBN_DEPT
	               ,NO_LEVEL
	               ,NO_TREELVL
	               ,CD_DIVISION
	               ,CD_REGION
	               ,NO_LVLSEQ
	               ,NO_SORT
	               ,NO_SORT2
	               ,CD_COMPANY
	               ,DT_FROM
	               ,DT_TO
				   ,DT_CHANGE
	               ,NM_REMARK
	               ,YN_FOREIGN
	               ,CD_DEPT_GR
	               ,CD_COSTCT
	               ,CD_SEC
	               ,CD_ACC
	               ,YN_USE
	               ,YN_VIEW
	               ,CD_DEPT00
	               ,CD_DEPT01
	               ,CD_DEPT02
	               ,CD_DEPT03
	               ,CD_DEPT04
	               ,CD_DEPT05
	               ,CD_DEPT06
	               ,CD_DEPT07
	               ,CD_DEPT08
	               ,CD_DEPT09
	               ,CD_DEPT10
	               ,NO_REGIST
	               ,DT_REGIST
	               ,NO_MODIFY
	               ,DT_MODIFY
       )
       select       @CD_DEPT
	               ,@NM_DEPT
	               ,@NM_DEPT_S
	               ,@NM_DEPT_ENG
	               ,@GBN_DEPT
	               ,@NO_LEVEL
	               ,@NO_TREELVL
	               ,@CD_DIVISION
	               ,@CD_REGION
	               ,@NO_LVLSEQ
	               ,@NO_SORT
	               ,@NO_SORT2
	               ,@CD_COMPANY
	               ,@DT_FROM
	               ,@DT_TO
				   ,@DT_CHANGE
	               ,@NM_REMARK
	               ,'0'  --@YN_FOREIGN
	               ,@CD_DEPT_GR
	               ,@CD_COSTCT
	               ,@CD_SEC
	               ,@CD_ACC
	               ,@YN_USE
	               ,@YN_VIEW 
	               ,@CD_DEPT00
	               ,@CD_DEPT01
	               ,@CD_DEPT02
	               ,@CD_DEPT03
	               ,@CD_DEPT04
	               ,@CD_DEPT05
	               ,@CD_DEPT06
	               ,@CD_DEPT07
	               ,@CD_DEPT08
	               ,@CD_DEPT09
	               ,@CD_DEPT10
	               ,@NO_REGIST
	               ,getdate()
	               ,@NO_MODIFY
	               ,getdate()

			   --/// 조직이력테이블에 등록처리..

				-- 조직변경이력 등록...
				insert into OG_DEPT_HIS(
				            CD_DEPT,
							CD_DEPT00,
							CD_DEPT01,
							CD_DEPT02,
							CD_DEPT03,
							CD_DEPT04,
							CD_DEPT05,
							CD_DEPT06,
							CD_DEPT07,
							CD_DEPT08,
							CD_DEPT09,
							CD_DEPT10,
							DT_FROM,
							DT_TO,
							DT_CHANGE,
							CHANGEGBN,
							REMARK,
							NO_REGIST,
							NO_MODIFY
							)            
                 select @CD_DEPT,
				        @CD_DEPT00,
					    @CD_DEPT01,
					    @CD_DEPT02,
					    @CD_DEPT03,
					    @CD_DEPT04,
					    @CD_DEPT05,
					    @CD_DEPT06,
					    @CD_DEPT07,
					    @CD_DEPT08,
					    @CD_DEPT09,
					    @CD_DEPT10,
						@DT_FROM,@DT_TO,@DT_CHANGE, -- 변경일자
						'신규등록',@NM_REMARK,@NO_REGIST,@NO_MODIFY 
    
		if @@ERROR > 0 begin
		  rollback tran
		end
		else begin
		 COMMIT TRAN
		end

    end -- 신규등록 종료 ================================================================================================
  end

	
END

 
