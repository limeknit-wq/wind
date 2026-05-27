
/********************************************************************************
* PROCEDURE Name:  [P_HU_PERSON_MOVE]
* author        :  IC,KIM
* version       :  1.0
* Created       :  2016.01.19
* Modify        :  
* Overview      :  조직이동 처리...
* INPUT         :  
* USED          :  
* Ex)           :  
* COMMENTS		:
*******************************************************************************/

  --  P_OG_DEPT_MOVE 'P','216726','0000001874','201602','ADMIN'
   

CREATE procedure [dbo].[P_OG_DEPT_MOVE]
	@GBN          varchar(1)  = 'P',  -- 처리구분.
	@CD_DEPT      varchar(10) = '',   -- 조직코드	
	@CD_DIVISION  varchar(10) = '' ,  -- 상위조직코드
	@DT_CHANGE    varchar(6)  = '',    -- 개편년월.
	@NM_REMARK    varchar(50) = '',  -- 개편사유.
	@NO_REGIST    varchar(10) = ''    -- 변경사원
as
 

declare @ERR_메시지   varchar(500)
declare @DT_FROM2  varchar(8),
        @DT_TO_CHK varchar(6)

set @DT_FROM2 = @DT_CHANGE + '01'
set @DT_TO_CHK = convert(char(6),DATEADD(month,-1,@DT_FROM2),112)

   if NOT EXISTS(select 'x' from og_dept_mst where cd_dept = @CD_DEPT ) begin
      set @ERR_메시지 = '  등록된 조직이 아닙니다. 조직 확인후 다시 등록하세요 !! ' 
	  Raiserror(@ERR_메시지,16, -1, '', '', '')
	  return -1 
   end 
       
if @GBN = 'P'  -- '개별'
begin

 -- 맨마직막 조직이 변경하려는 조직과 같을경우..처리..
 if exists ( select 'x' from og_dept_mst a where a.CD_DEPT = @CD_DEPT and CD_DIVISION = @CD_DIVISION)
 begin
     set @ERR_메시지 = '  이미 변경반영된 조직입니다. 조직 확인후 다시 등록하세요 !! ' 
	  Raiserror(@ERR_메시지,16, -1, '', '', '')
	  return -1
 end
 -- 해당월에 변경건이 있는지 체크...
 if exists ( select 'x' from OG_DEPT_HIS a where a.CD_DEPT = @CD_DEPT and a.DT_FROM = @DT_CHANGE)
 begin
     set @ERR_메시지 = '  해당월에 이미 변경된 조직이 있습니다.  조직 확인후 다시 등록하세요 !! ' 
	  Raiserror(@ERR_메시지,16, -1, '', '', '')
	  return -1
 end
 /* 
 -- 이동하려는 조직에 사원이 딸려있는지 체크...
 if exists ( select 'x' from HU_PERSON_MST a where a.CD_DEPT = @CD_DEPT )
 begin
     set @ERR_메시지 = '  이동하려는 조직에 소속된 사원이 있습니다.  사원이동후 다시 이동하세요 !! ' 
	  Raiserror(@ERR_메시지,16, 1, '', '', '')
	  return 
 end
 */

  -- 조직마스터에도 현재 조직으로 넣어준다...og_dept_mst 에는 항상 현재조직..  
  declare @CD_DEPT00 varchar(10)='',
          @CD_DEPT01 varchar(10)='',
		  @CD_DEPT02 varchar(10)='',
		  @CD_DEPT03 varchar(10)='',
		  @CD_DEPT04 varchar(10)='',  
		  @CD_DEPT05 varchar(10)='',
		  @CD_DEPT06 varchar(10)='',
		  @CD_DEPT07 varchar(10)='',
		  @CD_DEPT08 varchar(10)='',
		  @CD_DEPT09 varchar(10)='',
		  @CD_DEPT10 varchar(10)='',
		  @CD_DEPT_TEMP nvarchar(10) = ''  -- 임시, 조직코드 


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
				 from OG_DEPT_MST 
				where CD_DEPT = @CD_DIVISION -- 상위코드로... 
                
				if  @CD_DEPT01 = ''                          select @CD_DEPT01 = @CD_DEPT_TEMP, @CD_DEPT_TEMP = ''   -- 회사,바로 아래..
				if (@CD_DEPT02 = '' and @CD_DEPT_TEMP <> '') select @CD_DEPT02 = @CD_DEPT_TEMP, @CD_DEPT_TEMP = ''  
				if (@CD_DEPT03 = '' and @CD_DEPT_TEMP <> '') select @CD_DEPT03 = @CD_DEPT_TEMP, @CD_DEPT_TEMP = ''  
				if (@CD_DEPT04 = '' and @CD_DEPT_TEMP <> '') select @CD_DEPT04 = @CD_DEPT_TEMP, @CD_DEPT_TEMP = ''  
				if (@CD_DEPT05 = '' and @CD_DEPT_TEMP <> '') select @CD_DEPT05 = @CD_DEPT_TEMP, @CD_DEPT_TEMP = ''  
				if (@CD_DEPT06 = '' and @CD_DEPT_TEMP <> '') select @CD_DEPT06 = @CD_DEPT_TEMP, @CD_DEPT_TEMP = ''  
				if (@CD_DEPT07 = '' and @CD_DEPT_TEMP <> '') select @CD_DEPT07 = @CD_DEPT_TEMP, @CD_DEPT_TEMP = ''  
				if (@CD_DEPT08 = '' and @CD_DEPT_TEMP <> '') select @CD_DEPT08 = @CD_DEPT_TEMP, @CD_DEPT_TEMP = ''  
				if (@CD_DEPT09 = '' and @CD_DEPT_TEMP <> '') select @CD_DEPT09 = @CD_DEPT_TEMP, @CD_DEPT_TEMP = ''  
				if (@CD_DEPT10 = '' and @CD_DEPT_TEMP <> '') select @CD_DEPT10 = @CD_DEPT_TEMP, @CD_DEPT_TEMP = ''  

				    
   --/////////////////////////////////////////////////////////////////////

 -- else begin
  begin Tran

    -- 조직마스터에 조직정보 변경...
    update a set 
	         CD_DEPT00 = @CD_DEPT00,
	         CD_DEPT01 = @CD_DEPT01,
			 CD_DEPT02 = @CD_DEPT02,
			 CD_DEPT03 = @CD_DEPT03,
			 CD_DEPT04 = @CD_DEPT04,
			 CD_DEPT05 = @CD_DEPT05,
			 CD_DEPT06 = @CD_DEPT06,
			 CD_DEPT07 = @CD_DEPT07,
			 CD_DEPT08 = @CD_DEPT08,
			 CD_DEPT09 = @CD_DEPT09,
			 CD_DEPT10 = @CD_DEPT10,
			 CD_DIVISION = @CD_DIVISION,
			 NM_REMARK = @NM_REMARK,
			 DT_CHANGE = @DT_CHANGE
	    from OG_DEPT_MST a
	   where a.CD_DEPT = @CD_DEPT 

  -- /// 조직변경이력 생성
  -- 종료일자 셋팅...
   update a
      set a.DT_TO = convert(char(6),DATEADD(month,-1,@DT_FROM2),112)
     from OG_DEPT_HIS a
    where a.CD_DEPT = @CD_DEPT
	  and a.SEQNO = ( select max(SEQNO) from OG_DEPT_HIS b
		                  where b.CD_DEPT = a.CD_DEPT)
   -- 신규이력 등록...
   insert into OG_DEPT_HIS(CD_DEPT, DT_FROM,DT_TO,DT_CHANGE,CHANGEGBN,REMARK,CD_DEPT00,CD_DEPT01,CD_DEPT02,CD_DEPT03,CD_DEPT04,CD_DEPT05,
		                   CD_DEPT06,CD_DEPT07,CD_DEPT08,CD_DEPT09,CD_DEPT10,NO_REGIST,DT_REGIST,NO_MODIFY,DT_MODIFY ) 
   select @CD_DEPT,
          @DT_CHANGE,  --CONVERT(NVARCHAR(8), getDate(), 112),
		  '999912',
		  CONVERT(NVARCHAR(8), getDate(), 112),'00',@NM_REMARK, --DT_TO,DT_CHANGE,CHANGEGBN,REMARK,
		  @CD_DEPT00,@CD_DEPT01,@CD_DEPT02,@CD_DEPT03,@CD_DEPT04,@CD_DEPT05,@CD_DEPT06,@CD_DEPT07,@CD_DEPT08,@CD_DEPT09,@CD_DEPT10,
		  @NO_REGIST,getdate(),--@DT_REGIST,
		  @NO_REGIST,getdate() --@DT_MODIFY 
  -- //////////////////////////////////////////////////////////////////////////////////////////////////////////////////
  
  -- 조직에 딸린 사원 조직변경이력 생성..
  if exists ( select 'x' from HU_PERSON_MST a where a.CD_DEPT = @CD_DEPT )
     begin

	     select NO_EMP,@CD_DEPT CD_DEPT,
		        @CD_DEPT00 CD_DEPT00,@CD_DEPT01 CD_DEPT01,@CD_DEPT02 CD_DEPT02,@CD_DEPT03 CD_DEPT03,@CD_DEPT04 CD_DEPT04,
				@CD_DEPT05 CD_DEPT05,@CD_DEPT06 CD_DEPT06,@CD_DEPT07 CD_DEPT07,@CD_DEPT08 CD_DEPT08,@CD_DEPT09 CD_DEPT09,@CD_DEPT10 CD_DEPT10
		  into #tmp_person 
		  from HU_PERSON_MST a where a.CD_DEPT = @CD_DEPT
		   
		 --1.사원마스터 변경..
		 update a 
		    set CD_DEPT   = b.CD_DEPT,
			    CD_DEPT00 = b.CD_DEPT00,
	            CD_DEPT01 = b.CD_DEPT01,
			    CD_DEPT02 = b.CD_DEPT02,
			    CD_DEPT03 = b.CD_DEPT03,
			    CD_DEPT04 = b.CD_DEPT04,
			    CD_DEPT05 = b.CD_DEPT05,
			    CD_DEPT06 = b.CD_DEPT06,
			    CD_DEPT07 = b.CD_DEPT07,
			    CD_DEPT08 = b.CD_DEPT08,
			    CD_DEPT09 = b.CD_DEPT09,
			    CD_DEPT10 = b.CD_DEPT10 
		   from HU_PERSON_MST a, #tmp_person b where a.NO_EMP = b.NO_EMP

          -- 2. 조직변경이력 생성
		   update a
		      set a.DT_TO = convert(char(6),DATEADD(month,-1,@DT_FROM2),112)
		     from HU_PERSON_HIS a, #tmp_person b
		    where a.NO_EMP = b.NO_EMP
			  and a.SEQNO = ( select max(SEQNO) from HU_PERSON_HIS b
								  where b.NO_EMP = a.NO_EMP)
								   
		   insert HU_PERSON_HIS
				  (NO_EMP, DT_FROM,DT_TO,DT_CHANGE,CHANGEGBN,REMARK,CD_DEPT00,CD_DEPT01,CD_DEPT02,CD_DEPT03,CD_DEPT04,CD_DEPT05,
				   CD_DEPT06,CD_DEPT07,CD_DEPT08,CD_DEPT09,CD_DEPT10,NO_REGIST,DT_REGIST,NO_MODIFY,DT_MODIFY  )
		   select a.NO_EMP,
				  @DT_CHANGE,  --CONVERT(NVARCHAR(8), getDate(), 112),
				  '999912',
				  CONVERT(NVARCHAR(8), getDate(), 112),'00',@NM_REMARK, --DT_TO,DT_CHANGE,CHANGEGBN,REMARK,
				  b.CD_DEPT00,b.CD_DEPT01,b.CD_DEPT02,b.CD_DEPT03,b.CD_DEPT04,b.CD_DEPT05,b.CD_DEPT06,b.CD_DEPT07,b.CD_DEPT08,b.CD_DEPT09,b.CD_DEPT10,
				  @NO_REGIST,getdate(),--@DT_REGIST,
				  @NO_REGIST,getdate() --@DT_MODIFY
			 from HU_PERSON_MST a, #tmp_person b where a.NO_EMP = b.NO_EMP

	 end 
  --//////////////////////////////////////////////////////////////////////////////////////////////////////////////////// 
  if @@ERROR > 0 begin
	 rollback tran
  end
  else begin
	 COMMIT TRAN
  end
end 
