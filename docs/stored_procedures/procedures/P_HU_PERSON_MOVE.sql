
/********************************************************************************
* PROCEDURE Name:  [P_HU_PERSON_MOVE]
* author        :  IC,KIM
* version       :  1.0
* Created       :  2016.01.19
* Modify        :  
* Overview      :  사원조직 변경처리...
* INPUT         :  
* USED          :  
* Ex)           :  
* COMMENTS		:
*******************************************************************************/

  --  P_HU_PERSON_MOVE 'P','216726','0000001874','201602','ADMIN'


CREATE procedure [dbo].[P_HU_PERSON_MOVE]
	@GBN       varchar(1) = 'P',  -- 개인한명..처리.
	@NO_EMP    varchar(10) = '',  -- 사원코드
	@CD_DEPT   varchar(10) = '',  -- 상위조직코드	
	@DT_CHANGE varchar(6) = '',   -- 발령기준년월.. 
	@NO_REGIST varchar(10) = ''   -- 변경사원
as
 

declare @ERR_메시지   varchar(500)
declare @DT_FROM2  varchar(8),
        @DT_TO_CHK varchar(6)

   if NOT EXISTS(select 'x' from og_dept_mst where cd_dept = @CD_DEPT ) begin
      set @ERR_메시지 = '  등록된 조직이 아닙니다. 조직 확인후 다시 등록하세요 !! ' 
	  Raiserror(@ERR_메시지,16, 1, '', '', '')
	  return 
   end

      
set @DT_FROM2 = @DT_CHANGE + '01'
set @DT_TO_CHK = convert(char(6),DATEADD(month,-1,@DT_FROM2),112)

if @GBN = 'P'  -- '개인'
begin

 -- 맨마직막 조직이 변경하려는 조직과 같을경우..처리..
 if exists ( select 'x' from HU_PERSON_MST a where a.NO_EMP = @NO_EMP and a.CD_DEPT = @CD_DEPT)
 begin
     set @ERR_메시지 = '  이미 변경반영된 조직입니다. 조직 확인후 다시 등록하세요 !! ' 
	  Raiserror(@ERR_메시지,16, 1, '', '', '')
	  return 
 end
 -- 해당월에 변경건이 있는지 체크...
 if exists ( select 'x' from HU_PERSON_HIS a where a.NO_EMP = @NO_EMP and a.DT_TO = @DT_TO_CHK)
 begin
     set @ERR_메시지 = '  해당월에 이미 변경된 조직이 있습니다.  조직 확인후 다시 등록하세요 !! ' 
	  Raiserror(@ERR_메시지,16, 1, '', '', '')
	  return 
 end

 -- else begin
  begin Tran
  -- /// 조직변경이력 생성
   update a
      set a.DT_TO = convert(char(6),DATEADD(month,-1,@DT_FROM2),112)
     from HU_PERSON_HIS a
    where a.NO_EMP = @NO_EMP
	  and a.SEQNO = ( select max(SEQNO) from HU_PERSON_HIS b
		                  where b.NO_EMP = a.NO_EMP)
   
   insert HU_PERSON_HIS
          (NO_EMP, DT_FROM,DT_TO,DT_CHANGE,CHANGEGBN,REMARK,CD_DEPT00,CD_DEPT01,CD_DEPT02,CD_DEPT03,CD_DEPT04,CD_DEPT05,
		   CD_DEPT06,CD_DEPT07,CD_DEPT08,CD_DEPT09,CD_DEPT10,NO_REGIST,DT_REGIST,NO_MODIFY,DT_MODIFY  )
   select @NO_EMP,
          @DT_CHANGE,  --CONVERT(NVARCHAR(8), getDate(), 112),
		  '999912',
		  CONVERT(NVARCHAR(8), getDate(), 112),'00','사원개인조직변경', --DT_TO,DT_CHANGE,CHANGEGBN,REMARK,
		  CD_DEPT00,CD_DEPT01,CD_DEPT02,CD_DEPT03,CD_DEPT04,CD_DEPT05,CD_DEPT06,CD_DEPT07,CD_DEPT08,CD_DEPT09,CD_DEPT10,
		  @NO_REGIST,getdate(),--@DT_REGIST,
		  @NO_REGIST,getdate() --@DT_MODIFY
	 from OG_DEPT_MST where CD_DEPT = @CD_DEPT
  -- //////////////////////////////////////////////////////////////////////////////////////////////////////////////////
    
  -- 사원마스터에도 현재 조직으로 넣어준다...hu_person_mst 에는 항상 현재조직..
  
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
		  @CD_DEPT10 varchar(10)=''

      select @CD_DEPT00 = CD_DEPT00,
	         @CD_DEPT01 = CD_DEPT01,
			 @CD_DEPT02 = CD_DEPT02,
			 @CD_DEPT03 = CD_DEPT03,
			 @CD_DEPT04 = CD_DEPT04,
			 @CD_DEPT05 = CD_DEPT05,
			 @CD_DEPT06 = CD_DEPT06,
			 @CD_DEPT07 = CD_DEPT07,
			 @CD_DEPT08 = CD_DEPT08,
			 @CD_DEPT09 = CD_DEPT09,
			 @CD_DEPT10 = CD_DEPT10
	   from OG_DEPT_MST 
	  where CD_DEPT = @CD_DEPT 

      update a set CD_DEPT = @CD_DEPT,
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
			 DT_CHANGE = @DT_CHANGE 
	    from HU_PERSON_MST a
	   where a.NO_EMP = @NO_EMP 
   --/////////////////////////////////////////////////////////////////////
  if @@ERROR > 0 begin
	 rollback tran
  end
  else begin
	 COMMIT TRAN
  end
end 

 
