 

  --exec P_계약상태변경_GA '731764', 'LA20151912542000', '20150518', '20150518', '청약철회', '수기수정', '', '130001', '청약철회'

CREATE procedure [dbo].[P_계약상태변경_GA]
    @계약코드 varchar(15) = '', 
	@보험사코드 varchar(10) = '',	
	@증권번호   varchar(50) = '',	
	@시작일자 varchar(10) = '',
	@종료일자 varchar(10) = '',
	@계약상태 varchar(20) = '',	
	@변경구분 varchar(20) = '',
	@비고	  varchar(200)= '',
	@등록자   varchar(15) = '',
	@계약상세상태 varchar(20) = ''
as


if not exists (select 'x' from 계약상태이력_GA where 계약코드 = @계약코드 and 증권번호 = @증권번호)
begin
    insert 계약상태이력_GA ( 계약코드, 보험사코드, 증권번호,  시작일자,  종료일자,    계약상태, 계약상세상태, 변경구분, 비고, 등록자)
	 select  계약코드, 제휴사, 증권번호, 계약일자, '99991231', 계약상태, 계약상세상태,'신규등록','',@등록자 from 계약마스터_GA where 계약코드 = @계약코드
end

 if isnull(@시작일자,'') = '' 
    select @시작일자 = Convert(varchar(10),GETDATE(),112)

    update a
       set a.종료일자 = convert(varchar(10),DATEADD(day,-1,@시작일자),112)
      from 계약상태이력_GA a
     where a.계약코드 = @계약코드
       and a.증권번호 = @증권번호 
       and a.일련번호 = (select MAX(b.일련번호) from 계약상태이력_GA b
                          where b.계약코드 = a.계약코드
						    and b.증권번호 = a.증권번호 
						  )

	  insert 계약상태이력_GA 
			 ( 계약코드, 보험사코드, 증권번호,  시작일자,  종료일자,    계약상태, 계약상세상태, 변경구분, 비고, 등록자)
	  values (@계약코드, @보험사코드, @증권번호, @시작일자, '99991231', @계약상태, @계약상세상태,@변경구분,@비고,@등록자)

      update 계약마스터_GA 
	     set 계약상태 = @계약상태,
		     계약상세상태 = @계약상세상태,
		     상태변경일자 = @시작일자
	   where 계약코드 = @계약코드


	   