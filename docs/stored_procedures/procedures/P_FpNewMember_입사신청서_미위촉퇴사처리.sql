
/*
 DESC : 미위촉퇴사 처리
 2019.03.28
 IC,Kim

 P_FpNewMember_입사신청서_미위촉퇴사처리 551, '000334','20190328','000313'
 */
 CREATE proc P_FpNewMember_입사신청서_미위촉퇴사처리
 @일련번호        int,
 @사원코드        varchar(10) ,
 @적용일자        varchar(8) ,
 @등록사원코드    varchar(10)
 as
  set nocount on;

  declare @MSG varchar(100)
    
 if not exists( select 'X' from 사원마스터v where 사원코드 = @사원코드 and 재직구분 = '003' and 재직상세 ='108')  -- 003:위촉대기, 108:후보자
    begin
	   set @MSG =' 미위촉퇴사 처리를 위한 조건에 해당하는 사원이 아닙니다. ';
	   --RAISERROR(@MSG,16,1); 
	  -- return;
	  Raiserror(@MSG,16, -1, '', '', '')
	  return -1 
    end
 else
    begin
	  
	  -- 1.사원마스터 반영
 
		  update a 
		     set 해촉일자 = @적용일자,
			     재직구분 = '002',  -- 해촉
				 재직상세 = '106',   -- 미해촉퇴사
				 수정사원코드 = @등록사원코드,
				 수정일자 = getdate()
		   from 사원마스터 a
		 where 사원코드 = @사원코드

	-- 2. 입사신청서 반영	 
		update a 
		   set 승인상태 = '06',
		       미위촉퇴사적용일자 = convert(varchar(8),getdate(),112),
			   수정사원코드 = @등록사원코드 ,
			   수정일자 = getdate()
		 from 사원_입사신청서 a
		where 일련번호 = @일련번호  

		
		--- 3. 승인처리 이력 등록
		insert into 사원_입사신청서_승인이력
		   (입사신청서_일련번호, 승인상태, 처리사원코드, 처리일자, 등록사원코드)
		select @일련번호 ,'06' , @등록사원코드,  convert(varchar(8),getdate(),112),@등록사원코드
		
		set @MSG =' 정상적으로 미위촉 퇴사 처리 되었습니다. ';
	    --RAISERROR(@MSG,16,-1); 
	    
    end
