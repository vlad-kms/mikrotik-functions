######################################
### :global sendEmail
### :global my2bool
### :global upper
### :global ipIsGray
### :global isBogon
### :global statusIF
### :global oneInterface2DDNS
### :global putItem2localDNS - update record DNS leasing address ocer DHCP
### :global reconnectIF
### :global pluginUpdDNSselectel
### :global nameDomainFromFullname
### :global logFunc
######################################

### initialize global variable ###
/system script run initVars

### add library parser JSON JParseFunctions ###
/system script run "JParseFunctions";global JSONLoad; global JSONLoads; global JSONUnload
### add library with functions work with string ###
/system script run "libString"
### add library plugins for working DNS hostingers ###
/system script run pluginDNS

/system script run script_WOL


#########################################################
# DEFINE functions ###########################################
#########################################################

:global sendEmail do={
##############################
#   Send e-mail
#   Input:
#      server -- smtp server
#      from ---- email account on whose behalf the letter is to be sent
#      pwd ----- password of account
#      pTO ----- to whom to send a letter
#      pCC ----- to whom to send a copy of the letter
#      subj ------ subj letter
#      pBODY - body letter
#      pPORT  - port smtp on server
#      pFILE --- file to send
#      pTLS ---- use tls or no
#   Output: Not
##############################

  :global my2bool
  :global upper
  :global islogFunc
  :global smtpserv
  :global Eaccount
  :global pass
  :global port
  :global tls

  :local isDeb [$my2bool value=$isDebug];
  :set $isDeb ([:tobool $isDeb] || [:tobool $islogFunc])

  :local serv $smtpserv;
  :local acct $Eaccount;
  :local passwd $pass;
  :local portL $port;
  :local lTLS  $tls;
  :local cc ""
  :local to ""

  :if ($isDeb) do={
    :log info "function: $0 START ============================================================="
  }

  :if ([:typeof $server]="str" && $server!="") do={ :set $serv $server }
  :if ([:typeof $from]="str" && $from!="") do={ :set $acct $from }
  :if ([:typeof $pwd]="str" && $pwd!="") do={ :set $passwd $pwd }
  :if ([:typeof $pCC]="str" && $pCC!="") do={ :set $cc $pCC }
  :if ([:typeof $pTO]="str" && $pTO!="") do={ :set $to $pTO }
  :if ([:typeof $pPORT]="num" && $pPORT>0) do={ :set $portL $pPORT }
  :if ([:typeof $pTLS]="str" && $pTLS!="") do={ :set $lTLS $pTLS }

  :if ($to="") do={ :set $to $cc }
  :if ($to="") do={ :set $to $Eaccount }

  :if ($isDeb) do={
    :log info "Input params:"
    :log info "IsDeb: $isDeb"
    :log info "islogFunc: $islogFunc"
    :log info "body: $body"
    :log info "subj: $subj"
    :log info "server: $server"
    :log info "from: $from"
    :log info "pwd: $pwd"
    :log info "pCC: $pCC"
    :log info "pTO: $pTO"
    :log info "pPORT: $pPORT"
    :log info "pTLS: $pTLS"
    :log info "Prepared params:"
    :log info "serv: $serv"
    :log info "acct: $acct"
    :log info "passwd: $passwd"
    :log info "cc: $cc"
    :log info "to: $to"
    :log info "portL: $portL"
    :log info "lTLS: $lTLS"
    :local typetls [:typeof $lTLS]
    :log info "typeof lTLS: $typetls"
  }
  # check the required parameters and exit without sending an email if they are inaccurate.
  :if ( $serv="" || $acct="" || $to="" ) do={
    :log error "Invalid parameters: smtp server, from, to. Letter not sent"
    :return false
  }

  #/tool e-mail send to=$to server=[:resolve ] subject="192.168.1.1 is Down!"
  #log $Eaccount
  #/tool e-mail send from=<$Eaccount> to=<$Eaccount> server=$smtpserv  tls=yes port=587 user=$Eaccount password=$pass subject="RosTeleCom is Down!"
  do {
    #:local res [/tool e-mail send from=$acct to=$to server=[:resolve "$serv"]  tls=$lTLS user=$acct password=$passwd subject=$subj body=$body cc=$cc as-value]
    #/tool e-mail send from=$acct to=$to server=[:resolve $serv]  tls=$lTLS port=$portL user=$acct password=$passwd subject=$subj body=$body cc=$cc
    :local isTLS [:tobool false]
    if ([$upper value=$lTLS]="YES") do={
      :set isTLS [:tobool true]
      :local res [/tool e-mail send from=$acct to=$to server=[:resolve "$serv"]  tls=yes port=$portL user=$acct password=$passwd subject=$subj body=$body cc=$cc as-value]
    }
    if ([$upper value=$lTLS]="STARTTLS") do={
      :set isTLS [:tobool true]
      :local res [/tool e-mail send from=$acct to=$to server=[:resolve "$serv"]  tls=starttls port=$portL user=$acct password=$passwd subject=$subj body=$body cc=$cc as-value]
    }
    if ( ! $isTLS ) do={
      :log error "Invalid parameters: tls: $lTLS. Letter not sent"
      :return false
    }
  } on-error={
    :log error "Error send letter:"
  }
  :if ($isDeb) do={
    :log info "function: $0 END ============================================================="
  }
}

:global my2bool do={
###############################
#   Converting value to boolean.
#   You can use both named parameters and positional parameters.
#   Use:
#   $my2bool value=$arg
#   $my2bool $arg
#   Input:
#      value / $1 - value to convert (bool, num, str, array, nothing, nil)
#   Output: Bool (true or false)
#      false -
#           1) If nothing or nil is passed;
#           2) If the transferred number is 0;
#           3) If the string "false", "f", "0", "", "no", "n", "nil", "null" is passed (case-insensitive);
#           4) If boolean false is passed;
#           5) If an empty array is passed;
#      true  - in all other cases
###############################
  :global upper;

  :local inputVal $value;
  :if ([:typeof $inputVal] = "nothing") do={
    :set inputVal $1;
  }

  :local res false;
  :local vType [:typeof $inputVal];

  :if ($vType != "nothing" && $vType != "nil") do={
    :if ($vType = "str") do={
      :if ([:len $inputVal] = 0) do={
        :set res false;
      } else={
        :local val [$upper value=$inputVal];
        :if ($val = "FALSE" || $val = "F" || $val = "0" || $val = "NO" || $val = "N" || $val = "NIL" || $val = "NULL") do={
          :set res false;
        } else={
          :set res true;
        }
      }
    } else={
      :if ($vType = "array") do={
        :if ([:len $inputVal] > 0) do={
          :set res true;
        } else={
          :set res false;
        }
      } else={
        :local conv [:tobool $inputVal];
        :if ([:typeof $conv] = "bool") do={
          :set res $conv;
        } else={
          :set res false;
        }
      }
    }
  }

  :return $res;
}

:global upper do={
##############################
#   Converting a string to upper or lower case. Only ASCII ENG is converted
#   You can use both named parameters and positional parameters.
#   Use:
#   upper value=text, upper value=text dir=L, upper text dir=L, upper dir=L text, upper text L
#   Input:
#      value / $1   - string to convert
#      dir   / $2   - Indicates which register to convert, UPPER or LOWER.
#                   If the string "l", "L", "0", "" or the number 0 is passed, then LOWER.
#                   If nothing is transmitted and in other cases UPPER.
#                   DEFAULT: UPPER
#   Output:
#      String in the required register, UPPER or LOWER
##############################
  # Собираем позиционные аргументы в массив (индексация с 0)
  :local posArgs {$1; $2; $3};
  :local pp 0;
  # 1. Берем value (если не задан по имени — берем текущий позиционный и сдвигаем счетчик)
  :local inputVal $value;
  :if ([:typeof $inputVal] = "nothing") do={
    :set inputVal ($posArgs->$pp);
    :set pp ($pp + 1);
  }
  # 2. Берем dir (если не задан по имени — берем следующий позиционный и сдвигаем счетчик)
  :local inputDir $dir;
  :if ([:typeof $inputDir] = "nothing") do={
    :set inputDir ($posArgs->$pp);
    :set pp ($pp + 1);
  }

#  :local inputVal $value;
#  :if ([:typeof $inputVal] = "nothing") do={
#    :set inputVal $1;
#  }
#  :local inputDir $dir;
#  :if ([:typeof $inputDir] = "nothing") do={
#    :set inputDir $2;
#  }

  :if ([:typeof $inputVal] = "nothing" || [:typeof $inputVal] = "nil") do={
    :return "";
  }
  :local strVal [:tostr $inputVal];
  :local strLen [:len $strVal];
  :if ($strLen = 0) do={
    :return "";
  }

  :local lowerChars "abcdefghijklmnopqrstuvwxyz";
  :local upperChars "ABCDEFGHIJKLMNOPQRSTUVWXYZ";
  :local direction 1;

  :if ([:typeof $inputDir] != "nothing" && [:typeof $inputDir] != "nil") do={
    :local d [:tostr $inputDir];
    :if ($d = "l" || $d = "L" || $d = "0" || $d = "") do={
      :set direction 0;
    }
  }

  :local result "";
  :for idx from=0 to=($strLen - 1) do={
    :local char [:pick $strVal $idx];
    :if ($direction != 0) do={
      :local pos [:find $lowerChars $char];
      :if ([:typeof $pos] = "num") do={
        :set char [:pick $upperChars $pos];
      }
    } else={
      :local pos [:find $upperChars $char];
      :if ([:typeof $pos] = "num") do={
        :set char [:pick $lowerChars $pos];
      }
    }
    :set result ($result . $char);
  }

  :return $result;
}

:global ipIsGray do={
###############################
#   Check if the ipv4 address is "gray" or public.
#   You can use both named parameters and positional parameters.
#   Input:
#      ipfull  / $1 - ipv4 address (with or without CIDR mask, e.g. 192.168.1.1 or 192.168.1.1/24)
#      isDebug / $2 - enable logging or disabled
#   Output:
#      true  - the address is "gray" (not public) or empty
#      false - the address is public
#      тип nothing - передан не ip address
#   Checked ranges:
#      0.0.0.0/8         Current network
#      10.0.0.0/8        Private network
#      100.64.0.0/10     Carrier-grade NAT
#      127.0.0.0/8       Loopback
#      169.254.0.0/16    Link-local
#      172.16.0.0/12     Private network
#      192.0.0.0/24      IETF Protocol Assignments
#      192.0.2.0/24      TEST-NET-1
#      192.168.0.0/16    Private network
#      198.18.0.0/15     Benchmark testing
#      198.51.100.0/24   TEST-NET-2
#      203.0.113.0/24    TEST-NET-3
#      224.0.0.0/4       Multicast
#      240.0.0.0/4       Reserved for future use
#      255.255.255.255/32 Limited broadcast
###############################
  :global my2bool;
  :global islogFunc;
  :global logFunc;

  ### Parse named and positional parameters ###
  :local posArgs {$1; $2};
  :local pp 0;

  :local inIp $ipfull;
  :if ([:typeof $inIp] = "nothing") do={
    :set inIp ($posArgs->$pp);
    :set pp ($pp + 1);
  }

  :local inDebug $isDebug;
  :if ([:typeof $inDebug] = "nothing") do={
    :set inDebug ($posArgs->$pp);
    :set pp ($pp + 1);
  }

  :local isDeb ([$my2bool $inDebug] || [$my2bool $islogFunc]);
  :local isBogon false;

  $logFunc topic=info isDebug=$isDeb prefix=(">>> $0 START: isDebug=$inDebug; ipfull=") text=$inIp

  :if ([:typeof $inIp] = "nothing" || [:len $inIp] = 0) do={
    $logFunc topic=info isDebug=$isDeb prefix=("$0: ") text="IP is empty or nothing."
    $logFunc topic=info isDebug=$isDeb prefix=("<<< $0 END : IP= isBogon=") text="true"
    :return true;
  }

  ### Удалить маску CIDR, если она присутствует, и преобразовать в строгий тип 'ip' ###
  :local rawStr [:tostr $inIp];
  :local slashPos [:find $rawStr "/"];
  :if ([:typeof $slashPos] != "nil") do={
    :set rawStr [:pick $rawStr 0 $slashPos];
  }
  :local ipAddr [:toip $rawStr];
  :if ([:typeof $ipAddr] = "nothing" || $ipAddr = "" || [:typeof $ipAddr] = "nil") do={
    $logFunc topic=error isDebug=$isDeb prefix=("<<< $0 END : IP=$rawStr is not ip address") text=""
    :return;
  }

  :set isBogon ( ($ipAddr in 192.168.0.0/16) || ($ipAddr in 10.0.0.0/8) || ($ipAddr in 172.16.0.0/12) );
  :set isBogon ( $isBogon || ($ipAddr in 0.0.0.0/8) || ($ipAddr in 100.64.0.0/10) || ($ipAddr in 127.0.0.0/8) );
  :set isBogon ( $isBogon || ($ipAddr in 169.254.0.0/16) || ($ipAddr in 192.0.0.0/24) || ($ipAddr in 192.0.2.0/24) );
  :set isBogon ( $isBogon || ($ipAddr in 198.18.0.0/15) || ($ipAddr in 198.51.100.0/24) || ($ipAddr in 203.0.113.0/24) );
  :set isBogon ( $isBogon || ($ipAddr in 224.0.0.0/4) || ($ipAddr in 240.0.0.0/4) || ($ipAddr in 255.255.255.255/32) );

  $logFunc topic=info isDebug=$isDeb prefix=("<<< $0 END : IP=$ipAddr isBogon=") text=$isBogon
  :return $isBogon;
}

:global isBogon do={
##############################
#   Is ALIAS function ipisGray
#   Check if the ipv4 address is "gray" or public.
#   Input:
#      ipfull  / $1 - ipv4 address
#      isDebug / $2 - enable logging or disabled
#      тип nothing - передан не ip address
#   Output:
#      true   - the address is "gray", is not public
#      false - the address is public
##############################
  :global ipIsGray
  :global islogFunc
  :global my2bool

  ### Parse named and positional parameters ###
  :local posArgs {$1; $2};
  :local pp 0;

  :local inIp $ipfull;
  :if ([:typeof $inIp] = "nothing") do={
    :set inIp ($posArgs->$pp);
    :set pp ($pp + 1);
  }
  :local inDebug $isDebug;
  :if ([:typeof $inDebug] = "nothing") do={
    :set inDebug ($posArgs->$pp);
    :set pp ($pp + 1);
  }

  :local isDeb ([$my2bool value=$inDebug] || [$my2bool value=$islogFunc]);
  :return [$ipIsGray ipfull=$inIp isDebug=$isDeb]
}

:global statusIF do={
##############################
#   Get status interface (disabled or enabled, ipv4, ipv4 full, isBogon, active or not)
#      Input:
#         ifname - name interface (i-net, eth9-redcom, etc)
#         ifData - data for interface
##############################

  :global islogFunc
  :global isBogon
  :global my2bool

  :local isData [:tobool false]
  :local useAPI [:tobool false]

  :if ($islogFunc) do={
    :log info ("function $0 (" . $ifname . ") START ===========================")
  }

  :if ([:typeof $ifData]!="nothing") do={
    :set isData [:tobool true]
    :if ($islogFunc) do={
      :log info "ifData:"
      :log info $ifData
    }
    :if ([:typeof ($ifData->"isExternalDevice")]!="nothing") do={
      :set useAPI [$my2bool value=($ifData->"isExternalDevice")]
    }
  }

  :if ($islogFunc) do={
    :log info ("isData: " . $isData . "; useAPI: " . $useAPI)
  }

  :local result [:toarray ""]
  :local ifIds [/interface find name=$ifname]

  # Защита 1: если интерфейс не найден в системе
  :if ([:len $ifIds] = 0) do={
    :if ($islogFunc) do={
      :log warning ("function $0: interface '" . $ifname . "' not found!")
    }
    :set ($result->"disabled") true
    :set ($result->"running") false
    :set ($result->"ipm") ""
    :set ($result->"ip") ""
    :set ($result->"isBogon") true
    :return $result
  }

  :local r [/interface get [:pick $ifIds 0]]
  :set ($result->"disabled") ($r->"disabled")
  :set ($result->"running") ($r->"running")
  :local ipad ""

  :if ($result->"running") do={
    :if ($useAPI) do={
      ### disable all address list "list_getip_"
      :foreach li in=[/ip firewall address-list find list~"list_getip_"] do={ /ip firewall address-list disable $li }
      ### enable address list "list_getip_".$ifname
      :foreach li in=[/ip firewall address-list find list=("list_getip_" . $ifname)] do={ /ip firewall address-list enable $li }
      :delay 3
      # Защита 2: перехват ошибок сети при запросе внешнего API
      :do {
        :local res [/tool fetch url="https://ipv4-internet.yandex.net/api/v0/ip" mode=https http-method=get as-value output=user];
        #:local res [/tool fetch url="https://yandex.net" mode=https http-method=get as-value output=user]
        :local lip ($res->"data")
        :if ([:pick $lip 0 1] = "\"") do={
          :set lip [:pick $lip 1 ([:len $lip] - 1)]
        }
        :local parsedIp [:toip $lip]
        :if ([:typeof $parsedIp] = "ip") do={
          :set ipad ([:tostr $parsedIp] . "/32")
        }
        :if ($islogFunc) do={
          :log info "res API:"
          :log info $res
        }
      } on-error={
        :if ($islogFunc) do={
          :log warning ("function $0: failed to fetch external IP for " . $ifname)
        }
      }
    } else={
      # Защита 3: безопасное чтение первого активного IP-адреса
      :local ipIds [/ip address find interface=$ifname disabled=no]
      :if ([:len $ipIds] > 0) do={
        :set ipad [/ip address get [:pick $ipIds 0] address]
      }
    }
  }

  :set ($result->"ipm") $ipad
  :set ($result->"isBogon") [$isBogon ipfull=$ipad]

  # Отрезаем маску подсети, если она есть
  :local slashPos [:find $ipad "/"]
  :if ([:typeof $slashPos] = "num") do={
    :set ipad [:pick $ipad 0 $slashPos]
  }
  :set ($result->"ip") $ipad

  :if ($islogFunc) do={
    :log info "Status:"
    :log info $result
    :log info ("function $0 (" . $ifname . ") END ===========================")
  }

  :return $result
}

#DEPRECATED. Можно не разбирать эту функцию
:global oneInterface2DDNS do={
##############################
#   Update a DNS record for one interface
#   Input:
#      iface       -- str Name interface
#      isDebug -- enable logging or not
#      interfacesData - data on the interface on the DNS hoster for DNS record,
#                                    :global $ddnsInterfacesParamsDef in this array, all settings for DDNS apidns are default, unless interfacesData is passed
##############################

  :global islogFunc;
  :global ddnsInterfacesParamsDef;
  :global statusIF;
  :global my2bool;
  :global sendEmail;
  :global upper;
  :global nameDomainFromFullname;
  :global updateRecordSelectel;

  ### initialize logging flag ###
  :local isDeb [$my2bool value=$isDebug];
  :set $isDeb ([:tobool $isDeb] || [:tobool $islogFunc])
  :if ($isDeb) do={
    :log info "START function $0 ===============================================";
  }

  ### find out what data on the interfaces to use ###
  :local ddnsInterfacesParams [:toarray ""];
  :if ([:typeof $interfacesData]="nothing") do={
     ### array with interface data not sent ###
    :set ddnsInterfacesParams $ddnsInterfacesParamsDef
  } else={
    :set ddnsInterfacesParams $interfacesData
  }
  :set ($ddnsInterfacesParams->"results"->"r_oneInterface2DDNS") [:tobool false]

  :if ($isDeb) do={
    :log info $iface
    :log info ($ddnsInterfacesParams->"default")
    #:log info [:typeof ($ddnsInterfacesParams->"default")]
    #:log info [:typeof ($ddnsInterfacesParams->"$iface")]
    :if ([:typeof ($ddnsInterfacesParams->"$iface")]!=nil && [:typeof ($ddnsInterfacesParams->"$iface")]!="nothing" && [:len ($ddnsInterfacesParams->"$iface")]!=0) do={
      :log info ($ddnsInterfacesParams->"$iface")
    }
  }

  ### no transferred interface in settings for DNS ###
  :if ([:typeof ($ddnsInterfacesParams->"$iface")]="nil" || [:typeof ($ddnsInterfacesParams->"$iface")]="nothing" || [:len ($ddnsInterfacesParams->"$iface")]=0) do={
    :log warning ("No transferred interface in settings for DNS")
    #:return (false)
    :return $ddnsInterfacesParams;
  }
  ### check if URL exists in parameters DNS API
  :local url ""
  ### There is a server API url in the parameters default ###
  :if ( [:typeof ($ddnsInterfacesParams->"default"->"url")]="str") do={
    :set $url ($ddnsInterfacesParams->"default"->"url")
  }
  ### Server API url in adapter parameters ###
  :if ( [:typeof ($ddnsInterfacesParams->"$iface"->"url")]="str" && [:len ($ddnsInterfacesParams->"$iface"->"url")]!=0 ) do={
    :set $url ($ddnsInterfacesParams->"$iface"->"url")
  }
  :if ( $url="" ) do={
    :log warning ("No API server for this interface to DNS")
    #:return (false);
    :return $ddnsInterfacesParams;
  }
  :if ($isDeb) do={
    :log info "url: $url"
  }
  ### check the existence login in parameters ###
  :local user ""
  :if ([:typeof ($ddnsInterfacesParams->"default"->"user")]!="nothing") do={
    :set user ($ddnsInterfacesParams->"default"->"user");
  }
  :if ([:typeof ($ddnsInterfacesParams->"$iface"->"user")]!="nothing") do={
    :set user ($ddnsInterfacesParams->"$iface"->"user");
  }
  :if ($islogFunc=true || $isDeb) do={
    :log info "user: $user"
  }
  ### check the existence password ###
  :local pass ""
  :if ([:typeof ($ddnsInterfacesParams->"default"->"password")]!="nothing") do={
    :set pass ($ddnsInterfacesParams->"default"->"password");
  }
  :if ([:typeof ($ddnsInterfacesParams->"$iface"->"password")]!="nothing") do={
    :set pass ($ddnsInterfacesParams->"$iface"->"password");
  }
  :if ($isDeb) do={
    :log info "pwd: $pass"
  }
  ### check the existence hostname ###
  :if ( [:typeof ($ddnsInterfacesParams->"$iface"->"hostname")]="nothing" || [:len ($ddnsInterfacesParams->"$iface"->"hostname")]=0) do={
    :log warning "Hostname not defined"
    #:return (false)
    :return $ddnsInterfacesParams;
  }
  :local hostname ($ddnsInterfacesParams->"$iface"->"hostname")
  :if ($isDeb) do={
    :log info "hostname: $hostname"
  }
  ### check the existence ip address ###
  :local ip ""
  :if ( [:typeof ($ddnsInterfacesParams->"$iface"->"ip")]!="nothing" && [:len ($ddnsInterfacesParams->"$iface"->"ip")]!=0) do={
    :set ip ($ddnsInterfacesParams->"$iface"->"ip")
  }
  ### is exists in data ip OLD address ###
  :local oldIP ""
  :if ( [:typeof ($ddnsInterfacesParams->"$iface"->"oldIP")]!="nothing" && [:len ($ddnsInterfacesParams->"$iface"->"oldIP")]!=0) do={
    :set oldIP ($ddnsInterfacesParams->"$iface"->"oldIP");
  }
  :if ($isDeb) do={
    :log info "ip address OLD: $oldIP"
  }
  ### check the existence typeDNS ###
  :local typeDNS "avv"
  :if ([:typeof ($ddnsInterfacesParams->"$iface"->"typeDNS")]!="nothing") do={
    :set typeDNS ($ddnsInterfacesParams->"$iface"->"typeDNS");
  }
  :set typeDNS [$upper value=$typeDNS]
  :if ($isDeb) do={
    :log info "typeDNS: $typeDNS"
  }
  ### check the existence domain ###
  :local domain ""
  :if ([:typeof ($ddnsInterfacesParams->"$iface"->"domain")]!="nothing" ) do={
    :set domain ($ddnsInterfacesParams->"$iface"->"domain");
  }
  :if ($domain="") do={
    ### try to get the domain name out of the hostname, if domain not passed in the parameters ###
    :set domain [$nameDomainFromFullname nameFQDN=$hostname isDebug=$isDeb]
  }
  :if ($isDeb) do={
    :log info "domain: $domain"
  }
  ### Analyze checkBogon ###
  :local chBg true;
  :if ([:typeof ($ddnsInterfacesParams->"$iface"->"checkBogon")]!="nothing" ) do={
    :set chBg [$my2bool value=($ddnsInterfacesParams->"$iface"->"checkBogon")]
  }
  :if ($isDeb) do={
    :log info "checkBogon: $chBg"
  }
  ### Analyze checkActive   #
  :local chAct true;
  :if ([:typeof ($ddnsInterfacesParams->"$iface"->"checkActive")]!="nothing" ) do={
    :set chAct [$my2bool value=($ddnsInterfacesParams->"$iface"->"checkActive")]
  }
  :if ($isDeb) do={
    :log info "checkActive: $chAct"
  }
  ### analyze maxReadRecordsDNS ###
  :local maxRR [:tonum 200];
  :do {
    :if ([:typeof ($ddnsInterfacesParams->"default"->"maxReadRecordsDNS")]!="nothing" ) do={
      :set maxRR [:tonum ($ddnsInterfacesParams->"default"->"maxReadRecordsDNS")]
    }
    :if ([:typeof ($ddnsInterfacesParams->"$iface"->"maxReadRecordsDNS")]!="nothing" ) do={
      :set maxRR [:tonum ($ddnsInterfacesParams->"$iface"->"maxReadRecordsDNS")]
    }
  } on-error={
    :set maxRR [:tonum 100]
  }
  :if ($isDeb) do={
    :log info "maxReadRecordDNS: $maxRR"
  }

  ### if interface is external device, then true ###
  :local isExternalDevice [:tobool false]
  :if ([:typeof ($ddnsInterfacesParams->"default"->"isExternalDevice")]!="nothing") do={
    :set isExternalDevice ($ddnsInterfacesParams->"default"->"isExternalDevice");
  }
  :if ([:typeof ($ddnsInterfacesParams->"$iface"->"isExternalDevice")]!="nothing") do={
    :set isExternalDevice ($ddnsInterfacesParams->"$iface"->"isExternalDevice");
  }
  :if ($islogFunc=true || $isDeb) do={
    :log info "isExternalDevice: $isExternalDevice"
  }

  ### status interface ###
  :local st [$statusIF ifname=$iface ifData=($ddnsInterfacesParams->"$iface")];
  :if ($isDeb) do={
    :log info "status $iface:"
    :log info $st
  }
  ### If the interface is not active and checkActive, exit ###
  :if ($st->"running"!=true && $chAct) do={
    :log warning "The interface $iface is not active and checkActive"
    #:return (false)
    :return $ddnsInterfacesParams;
  }

  :local isGray [:tobool false]
  :if ($ip="") do={
    :set ip ($st->"ip")
    :set isGray [:tobool ($st->"isBogon")]
  } else={
    :set isGray [:tobool ($isBogon ipfull=$ip)]
  }
  :if ($isDeb) do={
    :log info "ip address: $ip"
    :log info ("isGray: ".[:tostr $isGray])
  }
  ### If the address is "grey" (not public) and checkBogon, then exit ###
  :if ($isGray && $chBg) do={
    :log warning "The address is 'grey' (not public) and checkBogon"
    #:return (false)
    :return $ddnsInterfacesParams;
  }

  ### check if the address does not match with the old one, and if it does not match, change to DNS record ###
  :if ($oldIP!=$ip) do={
    ### set the flag for sending emails ###
    :local sm ([$my2bool value=($ddnsInterfacesParams->"default"->"sendEmail")] || [$my2bool value=($ddnsInterfacesParams->"$iface"->"sendEmail")]);
    :if ($isDeb) do={
      :log info "sendEmail: $sm"
    }
    ### change the address for hostname on the server ###
    :do {
      :local notFindPlugin [:tobool 1]
      :if ($typeDNS="AVV") do={
        :set notFindPlugin [:tobool 0]
        :local result [/tool fetch url="$url/$hostname/$ip/$user/$pass" as-value output=user http-method=post mode=https]
      }
      :if ($typeDNS="SELECTEL" && $notFindPlugin) do={
        :set notFindPlugin [:tobool 0]
        :local result [$updateRecordSelectel url=$url hostname=$hostname ip=$ip pass=$pass domain=$domain maxReadRecords=$maxRR isDebug=$isDeb plugin=$typeDNS iface=$iface data=$ddnsInterfacesParams]
      }
    } on-error={
      :log error "Error change host on valexeev DynDNS - $url/$hostname/$ip/$user/$pass"
      ### Send mail about unsuccessful host change in DNS ###
      :if ( $sm ) do={
        $sendEmail body=("Error change host on valexeev DynDNS - $url/$hostname/$ip/user/pass") subj="valexeev DynDNS" isDebug=$isDeb
      }
      #:return (false)
      :return $ddnsInterfacesParams;
    }
    :if ($isDeb) do={
      :log info "Change APIDNS record A for $hostname ip $ip on valexeev DynDNS - $url/$hostname/$ip/$user/$pass"
    }
    ### Send mail about successful host change in DNS ###
    :if ( $sm ) do={
      $sendEmail body=("Change APIDNS record A for $hostname ip $ip on valexeev DynDNS - $url/$hostname/$ip/user/pass") subj="valexeev DynDNS" isDebug=$isDeb
    }
  } else={
    :if ($isDeb) do={
      :log info "NOT change APIDNS record A for $hostname ip $ip:"
    }
  }
  :set ($ddnsInterfacesParams->$iface->"oldIP") $ip
  #:set $ddnsInterfacesParamsDef $ddnsInterfacesParams
  #:set $interfacesData $ddnsInterfacesParams
  #:log info ($ddnsInterfacesParams->"lte1");
  :if ($isDeb) do={
    :log info "END function $0 ===============================================";
  }
  :set ($ddnsInterfacesParams->"results"->"r_oneInterface2DDNS") [:tobool true]
  #:return (true);
  :return $ddnsInterfacesParams;
}

:global putItem2localDNS do={
##################################
#   Working with DNS in the local network. DNS must be Bind.
#   Called from the DHCP server when leasing and unleasing address
#   DNS server settings in an array input parameter paramsDNS.
#   If the parameters is not passed, then the global array $homeDNS is used.
#   Change A-record DNS of host and PTR-record DNS of host. Used by RFC 2136
#    Input:
#      action: ---- add|del, default add
#      hostname: -- hostname
#      ip:--------- ip host
#      pttl: ------ ttl, default = homeDNS->ttl
#      pzone: ----- zone, default = homeDNS->zone
#      pserver: --- server DNS, default = homeDNS->server
#      pkeyfile: -- file with key on server DNS, default = homeDNS->keyfile
#      pkeyname: -- name key in file with key on server DNS, default = homeDNS->keyName
#      isDebug: --- enable log or not
#   Output: none
##################################
  :global my2bool;
  :global islogFunc;
  :global homeDNS;

  # Calculate `isDeb` based on the `isDebug` parameter and the global variable `isLogFunc`.
  :set $isDeb ([$my2bool value=$isDebug] || [:tobool value=$islogFunc])
  # Calculate TTL:
  # if the parameter `pttl` is present, then `ttl` is equal to it;
  # otherwise, `ttl` is equal to the global variable `homeDNS->ttl`.
  :local ttl [:tonum ($homeDNS->"ttl")]
  :if ( [:typeof $pttl]!="nothing" && [:len $pttl]!=0) do={ :set ttl [:tonum $pttl]; }
  # Calculate zone:
  # if the parameter `pzone` is present, then `zone` is equal to it;
  # otherwise, `zone` is equal to the global variable `homeDNS->zone`.
  :local zone [:tostr ($homeDNS->"zone")]
  :if ( [:typeof $pzone]!="nothing" && [:len $pzone]!=0) do={ :set zone [:tostr $pzone]; }
  # if the parameter `pserver` is present, then `server` is equal to it;
  # otherwise, `server` is equal to the global variable `homeDNS->server`.
  :local server [:tostr ($homeDNS->"server")]
  :if ( [:typeof $pserver]!="nothing" && [:len $pserver]!=0) do={ :set server [:tostr $pserver]; }
  # Calculate operation, add or del records of host. Default is 'add'
  :local act "add"
  :if ([:typeof $action] != "nothing" && [:len $action] > 0) do={ :set act $action }
  # Calculate KeyFile:
  # if the parameter `pkeyfile` is present, then `keyfile` is equal to it;
  # otherwise, `keyfile` is equal to the global variable `homeDNS->keyfile`.
  :local keyfile [:tostr ($homeDNS->"keyFile")]
  :if ( [:typeof $pkeyfile]!="nothing" && [:len $pkeyfile]!=0) do={ :set keyfile $pkeyfile }
  # Calculate KeyName:
  # if the parameter `pkeyname` is present, then `keyname` is equal to it;
  # otherwise, `keyname` is equal to the global variable `homeDNS->keyName`.
  :local keyname [:tostr ($homeDNS->"keyName")]
  :if ( [:typeof $pkeyname]!="nothing" && [:len $pkeyname]!=0) do={ :set keyname $pkeyname }

  :if ($hostname!="" && $ip!="" && $server!="") do={
    # if hostname and ip and server is not empty
    :if ($isDeb) do={
      :log info "Input parameters:"
      :log info "  - action: $act"
      :log info "  - hostname: $hostname"
      :log info "  - ip: $ip"
      :log info "  - isDebug: $isDebug"
      :log info ("  - server: $server" . " (default " . ($homeDNS->"server") . ")")
      :log info ("  - zone: $zone" . " (default " . [:tostr ($homeDNS->"zone")] . ")")
      :log info ("  - ttl: $ttl" . " (default " . [:tostr ($homeDNS->"ttl")] .")")
      :log info ("  - keyfile: $keyfile" . " (default " . [:tostr ($homeDNS->"keyFile")] .")")
      :log info ("  - keyname: $keyname" . " (default " . [:tostr ($homeDNS->"keyName")] .")")
    }
    :do {
      # Call with positional parameters
      #:if ($isDeb) do={
      #  :log info "nsupdate-recvord $act $ip $hostname"
      #}
      #/system ssh-exec address=$server user=root command="$act $ip $hostname"
      # Call with named parameters
      :if ($isDeb) do={
        :log info "nsupdate-recvord -o $act -4 $ip -k $keyfile --key-name $keyname --ttl $ttl -h '$hostname'"
      }
      /system ssh-exec address=$server user=root command="-o $act -4 $ip -k $keyfile --key-name $keyname --ttl $ttl -h '$hostname'"
      :return true
    } on-error={
      :log warning "DNS Update failed: сервер $server недоступен для $hostname ($ip)"
      :return false
    }
  }
  :return false
}

:global reconnectIF do={
###############################
#   Reconnect the interface if the ip is gray and it is active
#   Input:
#      ifaces: - a list of interfaces to check that the address is not grayed out and enabled
#      isDebug: ---- enable logging or disabled
###############################
  :global my2bool;
  :global islogFunc;
  :global logFunc;

  :global alwaysEnableInterfaces;
  :global statusIF;
  :global ipIsGray;

  :local ifs;

  :local isDeb ([$my2bool value=$isDebug] || [$my2bool value=$islogFunc]);

  $logFunc topic=info isDebug=$isDeb prefix=(">>> $0 START: isDebug=$isDebug; ifaces=") text=$ifaces

  ### prepare a list of interfaces that check for enabled and gray address ###
  ### If the iface parameter is passed and it is an array or a string,
  ### then this is the list or interface name to check.
  ### For now, the string type is not considered. ###
  ### Very bad work of a microtic with types of variables. News ###
  :set ifs $alwaysEnableInterfaces;
  :if ( [:typeof $ifaces]="array") do={
    :set ifs ($ifaces);
  }
  :if ([:typeof $ifaces] = "str") do={
    :set ifs [:toarray "$ifaces"];
  }
  $logFunc topic=info isDebug=$isDeb text=("$0: Тип ifs: $([:typeof $ifs])")
  $logFunc topic=info isDebug=$isDeb prefix=("$0: ifs: ") text=$ifs
  :foreach iface in=$ifs do={
    :local stat [$statusIF ifname=$iface];
    :local isBogon [$ipIsGray ipfull=($stat->"ipm")]
    :local isEnb ($stat->"running")
    :local changeStatus false;
    $logFunc topic=info isDebug=$isDeb text=("$0: Тип iface: $([:typeof $iface])")
    $logFunc topic=info isDebug=$isDeb text=("$0: Interface: $iface")
    $logFunc topic=info isDebug=$isDeb text=("$0: Is private address: $isBogon")
    $logFunc topic=info isDebug=$isDeb prefix=("$0: stat") text=$stat
    $logFunc topic=info isDebug=$isDeb prefix=("$0: stat->ipm:") text=($stat->"ipm")
    $logFunc topic=info isDebug=$isDeb text=("$0: Тип isEnb: $([:typeof $isEnb])")
    $logFunc topic=info isDebug=$isDeb text=("$0: isEnb: $isEnb")
    $logFunc topic=info isDebug=$isDeb text=("$0: Тип isBogon: $([:typeof $isBogon])")
    $logFunc topic=info isDebug=$isDeb text=("$0: isBogon: $isBogon")
    :if ($isEnb) do={
      :if ($isBogon) do={
        $logFunc topic=info isDebug=$isDeb text=("$0: Enabled. But ip address is \"GRAY\" (not public). Reconnecting")
        /interface disable $iface
        :set changeStatus true
        :delay 3000ms
        /interface enable $iface
      }
    } else={
      $logFunc topic=info isDebug=$isDeb text=("$0: Disbaled. Enabling")
      :set changeStatus true
      /interface enable $iface
    }
    :if (!$changeStatus) do={
      $logFunc topic=info isDebug=$isDeb text=("$0: interface $iface NOT change status")
    } else={
      $logFunc topic=info isDebug=$isDeb text=("$0: interface $iface change status")
    }
  }
  $logFunc topic=info isDebug=$isDeb prefix=("<<< $0 END ")
}

:global nameDomainFromFullname do={
###############################
#   Get domain name from full FQDN hostname
#   Input:
#      nameFQDN: - full FQDN hostname, example sstp.alt.av-kms.ru
#      isDebug: ---- enable or disable logging
#   Output:
#      name domain, example alt.av-kms.ru
###############################
  :global my2bool;
  :global islogFunc;
  :global logFunc;

  #:global findPosix;
  :global findAndCount;

  :local isDeb ([$my2bool value=$isDebug] || [$my2bool value=$islogFunc]);

  $logFunc topic=info isDebug=$isDeb text=(">>> $0 START: nameFQDN=$nameFQDN; isDebug=$isDebug")

  :local ret ""
  :local searchArray [$findAndCount valueStr=$nameFQDN charSearch="." searchAll=true]
  $logFunc topic=info isDebug=$isDeb prefix=("$0 : searchArray=") text=$searchArray

  :local sCount ($searchArray->0)
  :if ($isDeb) do={
    :log info "sCount=$sCount"
  }
  $logFunc topic=info isDebug=$isDeb prefix=("$0 : sCount=$sCount") text=""
  :if  ($sCount>1) do={
    ### Is there a domain in the hostname, i.e. above the level of the 2nd domain (3rd, 4th, etc.) ###
    :set ret [:pick $nameFQDN (($searchArray->1)+1) [:len $nameFQDN]]
  } else={
    :set ret $nameFQDN
  }

  $logFunc topic=info isDebug=$isDeb prefix=("<<< $0 END return: ") text=$ret
  :return [:tostr $ret]
}

:global versionFirmware do={
###############################
#   Get version for upgrade firmware
#   Input:
#      isDebug: ---- enable or disable logging
#   Output:
#      name domain, example alt.av-kms.ru
###############################
  :global my2bool;
  :global islogFunc;
  :global logFunc;
  :global findAndCount;

  :local isDeb ([$my2bool value=$isDebug] || [:tobool $islogFunc]);

  $logFunc topic=info isDebug=$isDeb text=(">>> $0 START: isDebug: $isDebug")

  :local ret [:toarray ""]
  :local strVer [/system routerboard print as-value]
  :set ($ret->"ver") ($strVer->"upgrade-firmware")
#  :set ($ret->"ver") "78.1"

  :local findMV [$findAndCount valueStr=($ret->"ver") charSearch="."]

  $logFunc topic=info isDebug=$isDeb prefix="strVer: " text=$strVer
  $logFunc topic=info isDebug=$isDeb prefix="findMV: " text=$findMV

  :if ( ($findMV->0)>0 ) do={
    :set ($ret->"strMajor") [:pick ($ret->"ver") begin=0 end=($findMV->1)]
    :set ($ret->"intMajor") [:tonum ($ret->"strMajor")]
  } else={
    :set ($ret->"strMajor") "6"
  }

  $logFunc topic=info isDebug=$isDeb prefix=("<<< $0 END return: ") text=$ret
  :return $ret
}

:global logFunc do={
###############################
#   Logging
#   Input:
#      text    / $1 - text or array for logging, default ""
#      topic   / $2 - topic for :log (info, warning, error), default info
#      prefix  / $3 - prefix for text, default ""
#      isDebug / $4 - enable or disable logging, default == islogFunc
#   Output:
#      none
###############################
  :global islogFunc;
  :global my2bool;

  ### Parse named and positional parameters ###
  :local posArgs {$1; $2; $3; $4};
  :local pp 0;

  :local inText $text;
  :if ([:typeof $inText] = "nothing") do={
    :set inText ($posArgs->$pp);
    :set pp ($pp + 1);
  }

  :local inTopic $topic;
  :if ([:typeof $inTopic] = "nothing") do={
    :set inTopic ($posArgs->$pp);
    :set pp ($pp + 1);
  }

  :local inPrefix $prefix;
  :if ([:typeof $inPrefix] = "nothing") do={
    :set inPrefix ($posArgs->$pp);
    :set pp ($pp + 1);
  }

  :local inDebug $isDebug;
  :if ([:typeof $inDebug] = "nothing") do={
    :set inDebug ($posArgs->$pp);
    :set pp ($pp + 1);
  }

  # 1. Определяем, включено ли логирование
  :local logging ([$my2bool $inDebug] || [$my2bool $islogFunc]);

  # Если логирование включено
  :if ($logging) do={
    # 2. Локальная рекурсивная функция для сериализации массивов любой вложенности
    :local arr2str do={
      :local out "[";
      :local first true;
      :foreach k,v in=$arr do={
        :if (!$first) do={ :set out ($out . "; "); }
        :set first false;

        :if ([:typeof $v] = "array") do={
          # Рекурсивный вызов для вложенного массива
          :local sub [$self arr=$v self=$self];
          :set out ($out . "$k=" . $sub);
        } else={
          :set out ($out . "$k=" . [:tostr $v]);
        }
      }
      :return ($out . "]");
    }

    # 3. Формируем основное тело сообщения
    :local body "";
    :if ([:typeof $inText] = "array") do={
      :set body [$arr2str arr=$inText self=$arr2str];
    } else={
      :if (([:typeof $inText] != "nothing") && ([:typeof $inText] != "nil")) do={
        :set body [:tostr $inText];
      }
    }

    # 4. Добавляем prefix, если он передан
    :local pfx "";
    :if (([:typeof $inPrefix] != "nothing") && ([:typeof $inPrefix] != "nil")) do={
      :set pfx [:tostr $inPrefix];
    }

    :local fullMsg ($pfx . $body);

    # 5. Вывод в системный лог
    :if ($fullMsg != "") do={
      :if ($inTopic = "error") do={
        :log error $fullMsg;
      } else={
        :if ($inTopic = "warning") do={
          :log warning $fullMsg;
        } else={
          :log info $fullMsg;
        }
      }
    }
  }
}

######################################################################