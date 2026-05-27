/*
DESC : 위촉신청서, 승인 처리 결과 및 이력생성.

 select *  from 사원_입사신청서
 --  truncate table 사원_입사신청서 
  
 -- 사원코드 : 002010
 
 select   a.사원구분
		, a.재직구분
		, isnull(dbo.UFN_GET_NMCODE('HU202', a.재직구분),'') as 재직구분명
		, a.재직상세 
,* from 사원마스터 a where 사원코드 = '002010'

 select * from 사원_입사신청서_승인이력

 P_FpNewSawon_입사신청서_승인작업 's',1
  P_FpNewSawon_입사신청서_승인작업 'd',5
*/
 
CREATE proc [dbo].[P_FpNewSawon_입사신청서_승인작업] 
@구분            varchar(1) = 's',
@일련번호        bigint ,
@입사자_사원코드 varchar(10)='',
@승인상태        varchar(3)='',
@미결사유        varchar(200)='',
@등록사원코드    varchar(10)=''
as
   set nocount on;

   declare @위촉예정일 varchar(8),
           @이전_승인상태  varchar(3),
		   @MSG varchar(100),
		   @사원코드  varchar(10),
		   @Today varchar(8) = convert(varchar(8),getdate(),112)

	select @위촉예정일 = 위촉예정일, @이전_승인상태 = 승인상태 -- 최신변경된 위촉예정일 반영해준다..
          , @사원코드 = 입사자_사원코드
	from 사원_입사신청서 a
	where 일련번호 = @일련번호 

	 

if @구분 = 'i' begin  -------------------------------------

    update a 
	   set 승인상태 = @승인상태,
	       본사승인사원코드 = @등록사원코드,
		   본사승인일 = convert(varchar(8),getdate(),112),
		   미결사유 = @미결사유 
	 from 사원_입사신청서 a
	where 일련번호 = @일련번호 
   


   if @승인상태 in ('02', '04') begin   -- 승인, 보완완료 ----------------------------------------------------------------------------------------
   
        if exists ( select 'x' from 사원_입사신청서 where 일련번호 = @일련번호 
		                     and ( isnull(위촉제한_신용리스크,'') = '' or  isnull(위촉제한_보증보험,'') = '' or isnull(인터뷰결과,'') = '' or isnull(위촉예정일,'') ='' ) 
				  )
	    begin
	         SET @MSG = '   입력자료 내용이 부족합니다.   내용확인후 승인처리 하세요 !!     [승인불가]';

			 RAISERROR(@MSG,16,-1);
			 RETURN;
	    end

      -- 보증보험쪽 처리
	  -- 위촉일자 => 계약일자, 종료일 1년후 d-1 일 
	  --  select convert(varchar(8),dateadd(d, -1, dateadd(mm,12,'20190301')),112)
	   update a 
	     set 계약시작일 = @위촉예정일 , 계약종료일 = convert(varchar(8),dateadd(d, -1, dateadd(mm,12,@위촉예정일)),112),
		     보험시작일 = @위촉예정일 , 보험종료일 = convert(varchar(8),dateadd(d, -1, dateadd(mm,12,@위촉예정일)),112),
			 갱신일자   = convert(varchar(8),dateadd(mm,12,@위촉예정일),112)
		from 사원_FP입보관리 a
		where 사원코드 = @입사자_사원코드 
		  and 가입방식 ='B'
    --  select * from 사원_FP입보관리 where 사원코드 like '002%'
   	
	 -- select 특별위촉여부,* from 사원마스터 where 사원코드 ='002304'

      if exists(select 'x' from 사원_입사신청서 where 일련번호 = @일련번호 and 입사자_사원코드 =@입사자_사원코드  and isnull(인사반영여부,'N') = 'N')
	    begin  -- 위촉예정일이 당일자만 인사에 바로 반영	
		  
			  update hu
				 set 재직구분 = '001' ,  -- 위촉 (001)
					 재직상세 = '101' ,  -- 위촉 (101)
					 위촉일자 = @위촉예정일,
					 특별위촉여부 = b.위촉제한_본부승인
				from 사원마스터 hu
				left outer join 사원_입사신청서 b(nolock) on hu.사원코드 = b.입사자_사원코드
			   where 사원코드 = @입사자_사원코드 

			   -- 조직변경이력 ?? 시작년월 = 위촉예정일??
			   update a set 시작년월   = left(@위촉예정일,6),
			                직책위임월 = left(@위촉예정일,6),
							직책코드 = case when b.CD_AUTHORITY is null then a.직책코드 else b.CD_AUTHORITY end   -- 현재, 직책코드...셋팅...
			    from 사원점포변경이력 a
				  left outer join SY_SYSUSER b on a.사원코드 = b.ID_USER 
			      where 사원코드 = @입사자_사원코드 
				    and 종료년월 = '999912'

               -- 비밀번호 셋팅..
			   update a
				  set  -- select 
					 NO_PASSWORD = HASHBYTES('SHA2_512',convert(varchar,'Met!'+right(b.주민번호,7) )) 
				   , IMSI_PWD    = 'Met!'+right(b.주민번호,7) 
				   , DT_PASSWORD = case when isnull(b.위촉일자,'') = '' then convert(varchar(8),getdate(),112) else  b.위촉일자 end 
				   , NO_PASSPERIOD = 180 
				   , YN_USE = 'T'
			  from SY_SYSUSER$$ a
				inner join 사원마스터v b on b.사원코드 = a.ID_USER
			   where   a.ID_USER = @입사자_사원코드

			   -- 생손보 협회일자 반영  --------------------------------------
			   
					 -- H01, 생보  협회등록일, 교육수료일
					 if exists ( select 'x' from 사원_생손보협회등록말소이력 where 사원코드 = @입사자_사원코드   and 협회구분 = 'H01')
					    update a set 협회등록일자 = b.생보협회_등록일
						  from 사원_생손보협회등록말소이력 a 
						    inner join 사원_입사신청서 b on a.사원코드 = b.입사자_사원코드 
						  where 사원코드 = @입사자_사원코드   and 협회구분 = 'H01'
                    else
					   insert into 사원_생손보협회등록말소이력(사원코드, 협회구분, 협회등록일자,교육수료일자, 협회말소일자, 등록사원코드, 등록일자)
					    select 입사자_사원코드, 'H01', isnull(생보협회_등록일,''),등록교육수료일_생보, '99991231', a.수정사원코드,a.수정일자
					      from 사원_입사신청서 a
					      where not exists ( select 'x' from 사원_생손보협회등록말소이력 
										   where 사원코드 = a.입사자_사원코드   and 협회구분 = 'H01')
					        and 입사자_사원코드 = @입사자_사원코드
						    and 생보협회_등록일 <> ''
	
					 -- H03, 생보_3보험  협회등록일, 교육수료일
				    if exists ( select 'x' from 사원_생손보협회등록말소이력 where 사원코드 = @입사자_사원코드   and 협회구분 = 'H03')
					    update a set 협회등록일자 = b.생보협회_등록일
						  from 사원_생손보협회등록말소이력 a 
						    inner join 사원_입사신청서 b on a.사원코드 = b.입사자_사원코드 
						  where 사원코드 = @입사자_사원코드   and 협회구분 = 'H03'
                    else
					insert into 사원_생손보협회등록말소이력(사원코드, 협회구분, 협회등록일자,교육수료일자, 협회말소일자, 등록사원코드, 등록일자)
					 select 입사자_사원코드, 'H03', isnull(생보협회_등록일,''),등록교육수료일_3보, '99991231', a.수정사원코드,a.수정일자
					   from 사원_입사신청서 a
					  where not exists ( select 'x' from 사원_생손보협회등록말소이력 
										   where 사원코드 = a.입사자_사원코드   and 협회구분 = 'H03')
						and 입사자_사원코드 = @입사자_사원코드
						and 생보협회_등록일 <> ''
	

					 -- H02, 손보  협회등록일, 교육수료일
					insert into 사원_생손보협회등록말소이력(사원코드, 협회구분, 협회등록일자, 교육수료일자, 협회말소일자, 등록사원코드, 등록일자)
					 select 입사자_사원코드, 'H02', isnull(손보협회_등록일,''),등록교육수료일_손보, '99991231', a.수정사원코드,a.수정일자
					   from 사원_입사신청서 a
					  where not exists ( select 'x' from 사원_생손보협회등록말소이력 
										   where 사원코드 = a.입사자_사원코드  and 협회구분 = 'H02')
					     and 입사자_사원코드 = @입사자_사원코드
						-- and 손보협회_등록일 <> ''
						and 등록교육수료일_손보 <> ''	
						
					 -- 보수교육 대상자 추출....
					  insert into 사원_보수교육이력(사원코드, 보수교육구분, 보수교육시작일,보수교육종료일,보수교육년월,등록사원코드) 				  
				      select 사원코드, 협회구분, 
						  convert(varchar(8),dateadd(m,24,협회등록일자),112) 보수교육시작일,
						  convert(varchar(8),dateadd(m,30,협회등록일자),112) 보수교육종료일,
						  convert(varchar(6),dateadd(m,24,협회등록일자),112) 보수교육년월,
						  등록사원코드 
					 from 사원_생손보협회등록말소이력 a
					 where 사원코드 = @입사자_사원코드
					  and 협회구분 in ('H01','H03')
					  and not exists( select 'x' from 사원_보수교육이력 where a.사원코드 = 사원코드 and 보수교육구분 = a.협회구분 )
			
              -------------------------------------------------------------------------
              --  사원_상세1
			  if exists(select 1 from 사원_상세1 where 사원코드 = @입사자_사원코드 )
			    update a set 영업형태 = '개인',소득구분='AGENT' , 수정사원코드 = @등록사원코드 , 수정일자 = getdate()  
				  from 사원_상세1 a
				 where 사원코드 = @입사자_사원코드
              else
			     insert into 사원_상세1(사원코드, 영업형태, 소득구분, 등록사원코드, 등록일자, 수정사원코드, 수정일자)
				 select @입사자_사원코드 , '개인','AGENT' , @등록사원코드, getdate(),@등록사원코드,getdate()



			   -- 인사쪽 반영 체크...
			   update a
				  set 인사반영여부 = 'Y' , 인사반영일자 = getdate()
			   from 사원_입사신청서 a
			  where 일련번호 = @일련번호 

			  -- select * from 사원_입사신청서 where   위촉제한_본부승인 = 'Y'

			  -- 특별위촉인 경우,  인사유의자에 반영
			  if exists(select 'x' from 사원_입사신청서 where 일련번호 = @일련번호 and 위촉제한_본부승인 = 'Y') 
			  begin
			     exec P_FPAttentionListPgm_인사유의자_저장	'i',0,@입사자_사원코드, @Today,
				 	                                        '', '', '위촉신청시 특별위촉', '','','01','위촉신청시 특별위촉', @등록사원코드
              end
	    end	     
    end
	----------------------------------------------------------------------------------------------------------------------------------------------------
	
	 
	if @승인상태 in ('03') begin -- 미결 
		   update hu
			  set 재직구분 = '003' , -- 위촉대기 (003)
				  재직상세 = '108'   -- 후보자   (108)
			 from 사원마스터 hu
			where 사원코드 = @입사자_사원코드 
    end

	if @승인상태 = '05' begin -- 거절 
		  update hu
			 set 재직구분 = '003' , -- 위촉대기 (003)
				 재직상세 = '107'   -- 위촉취소 (107)
		    from 사원마스터 hu
		   where 사원코드 = @입사자_사원코드 
		   -- 로그인 못하게 처리.
		   update a set YN_USE ='F' from SY_SYSUSER a where no_emp = @입사자_사원코드
	end

	if @승인상태 = '08' begin -- 위촉취소
		  update hu
			 set 재직구분 = '003' , -- 위촉대기 (003)
				 재직상세 = '107'   -- 위촉취소 (107)
		    from 사원마스터 hu
		   where 사원코드 = @입사자_사원코드 

		  update a
		     set 교육취소 ='Y' , 취소사유 = '위촉취소 [최소일자 : '+ convert(varchar(8),getdate(),112) +' ]'
		    from 사원_교육관리 a where 사원코드 = @사원코드
		  
		   -- 로그인 못하게 처리.
		   update a set YN_USE ='F' from SY_SYSUSER a where no_emp = @입사자_사원코드

		   -- 기존 멘토인원수 카운팅 -1 처리  -------------------------------------------------------
		   declare @취소자_멘토사원코드 varchar(10),
		           @최소자_멘티인원  int

		   select @취소자_멘토사원코드 = 멘토_사원코드, @최소자_멘티인원 = 멘티_인원 
		     from 사원_입사신청서 
			where 입사자_사원코드 = @입사자_사원코드

		    update a set 멘티_인원 = 0
			  from 사원_입사신청서 a 
			 where 입사자_사원코드 = @입사자_사원코드

		    update a
			   set 멘티_인원 = 멘티_인원 - 1
		      from 사원_입사신청서 a 
			 where 멘토_사원코드 = @취소자_멘토사원코드 
			   and 멘티_인원 > @최소자_멘티인원
            ---------------------------------------------------------------------------------------------
	end

	---/// 승인처리 이력 등록
	if (@승인상태 <> @이전_승인상태)
	insert into 사원_입사신청서_승인이력
	   (입사신청서_일련번호, 승인상태, 미결사유, 처리사원코드, 처리일자, 등록사원코드)
	select @일련번호 ,@승인상태, @미결사유 , @등록사원코드,  convert(varchar(8),getdate(),112),@등록사원코드

 end -------------------------------------------
 
 if @구분 = 's' begin
 
	  select b.신청일자, b.신청자사원코드,g.지점명 as 신청_지점명, g.사원명 as 신청자,
			isnull(dbo.UFN_GET_NMCODE('HU224', a.승인상태),'') 승인상태명,
			a.승인상태, a.처리일자, a.처리사원코드 ,g1.지점명 as 승인_지점명, g1.사원명 as 승인자
	   from 사원_입사신청서_승인이력 a(nolock)
	   left outer join 사원_입사신청서 b(nolock) on a.입사신청서_일련번호 = b.일련번호 
	   left outer join 사원마스터v g (nolock) on b.신청자사원코드 = g.사원코드 
	   left outer join 사원마스터v g1(nolock) on a.처리사원코드 = g1.사원코드 
	  where 입사신청서_일련번호  = @일련번호
	  order by a.등록일자 desc
 
 end
 
if @구분 = 'd' begin 	
    if (@일련번호 is null) begin
        SET @MSG =@일련번호--'  일련번호 오류 ,  개발수정 요청   [삭제불가]';

		RAISERROR(@MSG,16,-1);
		RETURN;
	 end

     -- 위촉이 승인된경우에는, 삭제안되게 alert 띄워준다.
	 if exists ( select 'x' from 사원_후보자_영업사원 (nolock) where 일련번호 = @일련번호 and 본사_진행상태 = '02' ) 
	 begin
	         SET @MSG = '  이미 입사신청서 승인 처리가 되어 있는 사원입니다. [삭제불가]';

			 RAISERROR(@MSG,16,-1);
			 RETURN;
	 end

    -- 2020-11-17 추가, 사용인코드 체크
    if exists ( select 'x' from 사원_사용인코드 (nolock) where 사원코드 = @입사자_사원코드)
    begin
        SET @MSG = ' 등록된 사용인코드가 존재합니다. [삭제불가]';

        RAISERROR(@MSG,16,-1);
        RETURN;
    end

    -- 2020-11-17 추가, 계약체크
    if exists ( select 'x' from 계약마스터 (nolock) where 모집사원코드 = @입사자_사원코드 or 수금사원코드 = @입사자_사원코드)
    begin
        SET @MSG = ' 등록된 계약정보가 존재합니다. [삭제불가]';

        RAISERROR(@MSG,16,-1);
        RETURN;
    end

    -- 2020-11-17 추가, 계약체크 - 사업단
    if exists ( select 'x' from 계약마스터_GA (nolock) where 모집사원코드 = @입사자_사원코드 or 수금사원코드 = @입사자_사원코드)
    begin
        SET @MSG = ' 등록된 계약정보(사업단)가 존재합니다. [삭제불가]';

        RAISERROR(@MSG,16,-1);
        RETURN;
    end

    -- 2020-11-17 추가, 지급이력 체크
    if exists ( select 'x' from 수수료집계_사원 (nolock) where 사원코드 = @입사자_사원코드)
    begin
        SET @MSG = ' 수수료 지급이력이 존재합니다. [삭제불가]';

        RAISERROR(@MSG,16,-1);
        RETURN;
    end

    -- 2020-11-17 추가, 지급이력 체크
    if exists ( select 'x' from 수수료상세_사원 (nolock) where 사원코드 = @입사자_사원코드)
    begin
        SET @MSG = ' 수수료 지급이력이 존재합니다. [삭제불가]';

        RAISERROR(@MSG,16,-1);
        RETURN;
    end

    -- 2022-03-16 추가, 수수료 지급대상자 일경우 삭제 안되게
    -- 2022-04-11 추가, 나진화부장, 전체권한은 삭제가능하게 요청, 마감데이터가 남아있는것 설명 완료
	if exists ( select 'x' from SY_마감_사원마스터(nolock) where 사원코드 =  @입사자_사원코드)
        and exists( select 'X' from 사원마스터v (nolock) where 사원코드 = @등록사원코드 and 조직권한코드 <> '00' )
	 begin
        SET @MSG = ' 수수료 지급대상자로 마감이력이 존재합니다. 본사에 문의하세요[삭제불가]';

        RAISERROR(@MSG,16,-1);
        RETURN;
    end


    SELECT @입사자_사원코드 = a.사원코드
    from 사원_후보자_영업사원 a
    where a.일련번호 = @일련번호 

    delete a
    from 사원_후보자_영업사원 a
    where a.일련번호 = @일련번호  
       
    delete 사원마스터 where 사원코드 = @입사자_사원코드
    delete 사원점포변경이력 where 사원코드 = @입사자_사원코드
    delete 사원_직급변경이력 where 사원코드 = @입사자_사원코드 
    delete 사원_상세1 where 사원코드 = @입사자_사원코드
    delete 사원_상세2 where 사원코드 = @입사자_사원코드
    delete sy_sysuser where no_emp = @입사자_사원코드
    delete 사원_계좌정보 where 사원코드 = @입사자_사원코드 
    delete 사원_재정보증 where 사원코드 = @입사자_사원코드 
    delete 사원_교육관리 where 사원코드 = @입사자_사원코드
    delete 사원_내근상세정보 where 사원코드 = @입사자_사원코드
end