
{
    inputs = { } ;
    outputs =
        { self } :
            {
                lib =
                    let
                        check =
                            { config , lib , pkgs , ... } :
                                let
                                    eval =
                                        lib.evalModules
                                            {
                                                specialArgs = { inherit pkgs ; } ;
                                                modules =
                                                    [
                                                        checker
                                                        (
                                                            { ... } :
                                                                {
                                                                    config.inputs.check =
                                                                        {
                                                                            directory = config.inputs.directory ;
                                                                            invocations =
                                                                                [
                                                                                    {
                                                                                        arguments = config.inputs.arguments ;
                                                                                        standard-error = config.inputs.standard-error ;
                                                                                        standard-input = config.inputs.standard-input ;
                                                                                    }
                                                                                ] ;
                                                                            packages = config.inputs.packages ;
                                                                        } ;
                                                                }
                                                        )
                                                    ] ;
                                            } ;
                                    in
                                        {
                                            config.output =
                                                pkgs.testers.runNixOSTest
                                                    {
                                                        name = "check" ;
                                                        nodes.local =
                                                            { ... } :
                                                                {
                                                                    config.environment.systemPackages =
                                                                        [
                                                                            (
                                                                                pkgs.writeShellApplication
                                                                                    {
                                                                                        name = "execute" ;
                                                                                        runtimeEnv =
                                                                                            {
                                                                                                ARGUMENTS_JSON_FILE = builtins.toFile "arguments.json" ( builtins.toJSON config.inputs.arguments ) ;
                                                                                                DIRECTORY = config.inputs.directory ;
                                                                                                FAILURE = builtins.toString config.inputs.failure ;
                                                                                                HAS_STANDARD_INPUT = if config.inputs.standard-input == null then "false" else "true" ;
                                                                                                STANDARD_INPUT_FILE = if config.inputs.standard-input == null then "" else builtins.toFile "standard-input" config.inputs.standard-input ;
                                                                                            } ;
                                                                                        runtimeInputs =
                                                                                            [
                                                                                                config.inputs.packages.coreutils
                                                                                                config.inputs.packages.jq
                                                                                                eval.config.output
                                                                                            ] ;
                                                                                        text =
                                                                                            ''
                                                                                                readonly ARGUMENTS_JSON_FILE DIRECTORY FAILURE HAS_STANDARD_INPUT STANDARD_INPUT_FILE
                                                                                                mapfile -t ARGUMENTS < <( jq --raw-output '.[]' < "$ARGUMENTS_JSON_FILE" )
                                                                                                readonly ARGUMENTS
                                                                                                if [[ "$HAS_STANDARD_INPUT" == true ]]
                                                                                                then
                                                                                                    if failure "${ "$" }{ARGUMENTS[@]}" < "$STANDARD_INPUT_FILE"
                                                                                                    then
                                                                                                        jq --null-input --arg STAGE no-flag '{ "stage" : $STAGE }' >&2
                                                                                                        exit "$FAILURE"
                                                                                                    elif [[ -f "$DIRECTORY/flag.json" ]]
                                                                                                    then
                                                                                                        jq --arg STAGE flag '{ "stage" : $STAGE , "flag" : . }' "$DIRECTORY/flag.json" >&2
                                                                                                        exit "$FAILURE"
                                                                                                    fi
                                                                                                else
                                                                                                    exec 0<&-
                                                                                                    if failure "${ "$" }{ARGUMENTS[@]}"
                                                                                                    then
                                                                                                        jq --null-input --arg STAGE no-flag '{ "stage" : $STAGE }' >&2
                                                                                                        exit "$FAILURE"
                                                                                                    elif [[ -f "$DIRECTORY/flag.json" ]]
                                                                                                    then
                                                                                                        jq --arg STAGE flag '{ "stage" : $STAGE , "flag" : . }' "$DIRECTORY/flag.json" >&2
                                                                                                        exit "$FAILURE"
                                                                                                    fi
                                                                                                fi
                                                                                            '' ;
                                                                                    }
                                                                            )
                                                                        ] ;
                                                                } ;
                                                        testScript =
                                                            ''
                                                                local.wait_for_unit("multi-user.target")
                                                                ${ if config.inputs.mode == true then ''local.succeed("execute")'' else if config.inputs.mode == false then ''local.fail("execute")'' else "" }
                                                            '' ;
                                                    } ;
                                            key = "5274872736828332" ;
                                            options =
                                                {
                                                    inputs =
                                                        {
                                                            arguments = lib.mkOption { type = lib.types.listOf lib.types.str ; } ;
                                                            directory = lib.mkOption { default = "/build/checker/failure" ; type = lib.types.str ; } ;
                                                            failure = lib.mkOption { default = 246 ; type = lib.types.ints.between 233 255 ; } ;
                                                            mode = lib.mkOption { default = true ; type = lib.types.nullOr lib.types.bool ; } ;
                                                            packages =
                                                                {
                                                                    coreutils = lib.mkOption { default = pkgs.coreutils ; type = lib.types.package ; } ;
                                                                    jq = lib.mkOption { default = pkgs.jq ; type = lib.types.package ; } ;
                                                                } ;
                                                            standard-error = lib.mkOption { type = lib.types.str ; } ;
                                                            standard-input = lib.mkOption { type = lib.types.nullOr lib.types.str ; } ;
                                                        } ;
                                                    output = lib.mkOption { readOnly = true ; type = lib.types.package ; } ;
                                                } ;
                                        } ;
                        checks =
                            { lib , pkgs , ... } :
                                {
                                    config.output =
                                        [
                                            {
                                                check =
                                                    let
                                                        eval =
                                                            lib.evalModules
                                                                {
                                                                    specialArgs = { inherit pkgs ; } ;
                                                                    modules =
                                                                        [
                                                                            check
                                                                            (
                                                                                { ... } :
                                                                                    {
                                                                                        config.inputs =
                                                                                            {
                                                                                                arguments = [ "2414547739794287" "1471268797685419" ] ;
                                                                                                mode = true ;
                                                                                                standard-error = builtins.toJSON { arguments = [ "2414547739794287" "1471268797685419" ] ; standard-input = "1944477394464994" ; } ;
                                                                                                standard-input = "1944477394464994" ;
                                                                                            } ;
                                                                                    }
                                                                            )
                                                                        ] ;
                                                                } ;
                                                        in eval.config.output ;
                                                description =
                                                    ''
                                                        with standard input
                                                    '' ;
                                            }
                                            {
                                                check =
                                                    let
                                                        eval =
                                                            lib.evalModules
                                                                {
                                                                    specialArgs = { inherit pkgs ; } ;
                                                                    modules =
                                                                        [
                                                                            check
                                                                            (
                                                                                { ... } :
                                                                                    {
                                                                                        config.inputs =
                                                                                            {
                                                                                                arguments = [ "6541338239164389" "6248147861196952" ] ;
                                                                                                mode = true ;
                                                                                                standard-error = builtins.toJSON { arguments = [ "6541338239164389" "6248147861196952" ] ; standard-input = "1197846913783454" ; } ;
                                                                                                standard-input = "1197846913783454" ;
                                                                                            } ;
                                                                                    }
                                                                            )
                                                                        ] ;
                                                                } ;
                                                        in eval.config.output ;
                                                description =
                                                    ''
                                                        with standard input
                                                    '' ;
                                            }
                                            {
                                                check =
                                                    let
                                                        eval =
                                                            lib.evalModules
                                                                {
                                                                    specialArgs = { inherit pkgs ; } ;
                                                                    modules =
                                                                        [
                                                                            check
                                                                            (
                                                                                { ... } :
                                                                                    {
                                                                                        config.inputs =
                                                                                            {
                                                                                                arguments = [ "7635925473192647" "1581886561782891" ] ;
                                                                                                mode = false ;
                                                                                                standard-error = builtins.toJSON { arguments = [ "5216284846931137" "7223376629928364" ] ; } ;
                                                                                                standard-input = "8622447986992929" ;
                                                                                            } ;
                                                                                    }
                                                                            )
                                                                        ] ;
                                                                } ;
                                                        in eval.config.output ;
                                                description =
                                                    ''
                                                        Verify that execution fails when the observed arguments,
                                                        standard-error, and standard-input do not match the expected
                                                        invocation.

                                                        We give the test standard input.
                                                        it expects no standard input.

                                                        Enabling this test enables one to
                                                        1. verify that the checks actually do stuff
                                                        2. see what is supposed to be generated
                                                    '' ;
                                            }
                                            {
                                                check =
                                                    let
                                                        eval =
                                                            lib.evalModules
                                                                {
                                                                    specialArgs = { inherit pkgs ; } ;
                                                                    modules =
                                                                        [
                                                                            check
                                                                            (
                                                                                { ... } :
                                                                                    {
                                                                                        config.inputs =
                                                                                            {
                                                                                                arguments = [ "6715217338915877" "6625568541898981" ] ;
                                                                                                mode = false ;
                                                                                                standard-error = builtins.toJSON { arguments = [ "8224687523435132" "6482614695292339" ] ; standard-input = "7983639688771259" ; } ;
                                                                                                standard-input = null ;
                                                                                            } ;
                                                                                    }
                                                                            )
                                                                        ] ;
                                                                } ;
                                                        in eval.config.output ;
                                                description =
                                                    ''
                                                        Verify that execution fails when the observed arguments,
                                                        standard-error, and standard-input do not match the expected
                                                        invocation.

                                                        We do not give the test standard input.
                                                        it expects standard input.

                                                        Enabling this test enables one to
                                                        1. verify that the checks actually do stuff
                                                        2. see what is supposed to be generated
                                                    '' ;
                                            }
                                            {
                                                check =
                                                    let
                                                        eval =
                                                            lib.evalModules
                                                                {
                                                                    specialArgs = { inherit pkgs ; } ;
                                                                    modules =
                                                                        [
                                                                            check
                                                                            (
                                                                                { ... } :
                                                                                    {
                                                                                        config.inputs =
                                                                                            {
                                                                                                arguments = [ "3268182464231623" "7235655536541688" ] ;
                                                                                                mode = false ;
                                                                                                standard-error = builtins.toJSON { arguments = [ "7769365162772387" "1132583834751227" ] ; standard-input = "2437774715659432" ; } ;
                                                                                                standard-input = "5459936714974857" ;
                                                                                            } ;
                                                                                    }
                                                                            )
                                                                        ] ;
                                                                } ;
                                                        in eval.config.output ;
                                                description =
                                                    ''
                                                        Verify that execution fails when the observed arguments,
                                                        standard-error, and standard-input do not match the expected
                                                        invocation.

                                                        We give the test standard input.
                                                        it expects no standard input.

                                                        Enabling this test enables one to
                                                        1. verify that the checks actually do stuff
                                                        2. see what is supposed to be generated
                                                    '' ;
                                            }
                                        ] ;
                                    key = "7832842669782735" ;
                                    options =
                                        {
                                            output =
                                                lib.mkOption
                                                    {
                                                        readOnly = true ;
                                                        type =
                                                            let
                                                                type =
                                                                    lib.types.submodule
                                                                        {
                                                                            options =
                                                                                {
                                                                                    check = lib.mkOption { type = lib.types.package ; } ;
                                                                                    description = lib.mkOption { type = lib.types.str ; } ;
                                                                                } ;
                                                                        } ;
                                                                in lib.types.listOf type ;
                                                    } ;
                                        } ;
                                } ;
                        checker =
                            { config , lib , pkgs , ... } :
                                {
                                    config.output =
                                        let
                                            eval =
                                                lib.evalModules
                                                    {
                                                        specialArgs = { inherit pkgs ; } ;
                                                        modules =
                                                            [
                                                                implementation
                                                                (
                                                                    { ... } :
                                                                        {
                                                                            config.inputs =
                                                                                {
                                                                                    check = config.inputs.check ;
                                                                                    errors = config.inputs.errors ;
                                                                                    packages = config.inputs.packages ;
                                                                                } ;
                                                                        }
                                                                )
                                                            ] ;
                                                    } ;
                                            in eval.config.output ;
                                    key = "5132354416698669" ;
                                    options =
                                        {
                                            inputs =
                                                {
                                                    check =
                                                        lib.mkOption
                                                            {
                                                                type =
                                                                    lib.types.submodule
                                                                        {
                                                                            options =
                                                                                {
                                                                                    directory = lib.mkOption { default = "/build/checker/failure" ; type = lib.types.str ; } ;
                                                                                    errors =
                                                                                        {
                                                                                            arguments = lib.mkOption { default = 224 ; type = lib.types.ints.between 210 232 ; } ;
                                                                                            invocations = lib.mkOption { default = 247 ; type = lib.types.ints.between 233 255 ; } ;
                                                                                            standard-error = lib.mkOption { default = 203 ; type = lib.types.ints.between 187 209 ; } ;
                                                                                        } ;
                                                                                    invocations =
                                                                                        lib.mkOption
                                                                                            {
                                                                                                type =
                                                                                                    let
                                                                                                        type =
                                                                                                            lib.types.submodule
                                                                                                                {
                                                                                                                    options =
                                                                                                                        {
                                                                                                                            arguments = lib.mkOption { type = lib.types.listOf lib.types.str ; } ;
                                                                                                                            standard-error = lib.mkOption { type = lib.types.str ; } ;
                                                                                                                            standard-input = lib.mkOption { type = lib.types.nullOr lib.types.str ; } ;
                                                                                                                        } ;
                                                                                                                } ;
                                                                                                        in
                                                                                                            lib.types.addCheck
                                                                                                                ( lib.types.listOf type )
                                                                                                                (
                                                                                                                    invocations :
                                                                                                                        builtins.length invocations ==
                                                                                                                            builtins.length
                                                                                                                                (
                                                                                                                                    lib.unique
                                                                                                                                        (
                                                                                                                                            builtins.map
                                                                                                                                                (
                                                                                                                                                    invocation :
                                                                                                                                                        {
                                                                                                                                                            inherit ( invocation ) arguments standard-input ;
                                                                                                                                                        }
                                                                                                                                                )
                                                                                                                                                invocations
                                                                                                                                        )
                                                                                                                                )
                                                                                                                ) ;
                                                                                            } ;
                                                                                    packages =
                                                                                        {
                                                                                            coreutils = lib.mkOption { default = pkgs.coreutils ; type = lib.types.package ; } ;
                                                                                            jq = lib.mkOption { default = pkgs.jq ; type = lib.types.package ; } ;
                                                                                        } ;
                                                                                } ;
                                                                        } ;
                                                            } ;
                                                    errors =
                                                        {
                                                            planned = lib.mkOption { default = 149 ; type = lib.types.ints.between 141 163 ; } ;
                                                        } ;
                                                    packages =
                                                        {
                                                            coreutils = lib.mkOption { default = pkgs.coreutils ; type = lib.types.package ; } ;
                                                            jq = lib.mkOption { default = pkgs.jq ; type = lib.types.package ; } ;
                                                        } ;
                                                } ;
                                            output = lib.mkOption { readOnly = true ; type = lib.types.package ; } ;
                                        } ;
                                } ;
                        implementation =
                            { config , lib , pkgs , ... } :
                                {
                                    config.output =
                                        let
                                            check =
                                                pkgs.writeShellApplication
                                                    {
                                                        name = "failure" ;
                                                        runtimeEnv =
                                                            {
                                                                ARGUMENTS_EXIT_CODE = builtins.toString config.inputs.check.errors.arguments ;
                                                                DIRECTORY = config.inputs.check.directory ;
                                                                INVOCATIONS_EXIT_CODE = builtins.toString config.inputs.check.errors.invocations ;
                                                                INVOCATIONS_FILE = builtins.toFile "invocations.json" ( builtins.toJSON ( builtins.map ( invocation :  invocation // { standard-error = builtins.fromJSON invocation.standard-error ; standard-output = "" ; status = config.inputs.errors.planned ; } ) config.inputs.check.invocations ) ) ;
                                                                STANDARD_ERROR_EXIT_CODE = builtins.toString config.inputs.check.errors.standard-error ;
                                                            } ;
                                                        runtimeInputs = [ implementation config.inputs.check.packages.coreutils config.inputs.check.packages.jq ] ;
                                                        text =
                                                            ''
                                                                readonly ARGUMENTS_EXIT_CODE DIRECTORY INVOCATIONS_FILE STANDARD_ERROR_EXIT_CODE
                                                                mkdir --parents "$DIRECTORY"
                                                                cleanup ( ) {
                                                                    EXIT_CODE="$?"
                                                                    readonly EXIT_CODE
                                                                    if [[ -f "$DIRECTORY/flag.json" ]] && [[ "$EXIT_CODE" != 0 ]]
                                                                    then
                                                                        jq --sort-keys "$DIRECTORY/flag.json" > "$DIRECTORY/flag.json.old"
                                                                        jq \
                                                                        --sort-keys \
                                                                        --argjson EXIT_CODE "$EXIT_CODE" \
                                                                        --arg INVOCATIONS_FILE "$INVOCATIONS_FILE" \
                                                                        --arg STAGE old-trap \
                                                                        '{
                                                                            "exit-code" : $EXIT_CODE ,
                                                                            "flag" : . ,
                                                                            "invocations-file" : $INVOCATIONS_FILE ,
                                                                            "stage" : $STAGE
                                                                        }' "$DIRECTORY/flag.json.old" > "$DIRECTORY/flag.json"
                                                                    elif [[ ! -f "$DIRECTORY/flag.json" ]] && [[ "$EXIT_CODE" != 0 ]]
                                                                    then
                                                                        jq \
                                                                        --null-input \
                                                                        --sort-keys \
                                                                        --argjson EXIT_CODE "$EXIT_CODE" \
                                                                        --arg INVOCATIONS_FILE "$INVOCATIONS_FILE" \
                                                                        --arg STAGE new-trap \
                                                                        '{
                                                                            "exit-code" : $EXIT_CODE ,
                                                                            "invocations-file" : $INVOCATIONS_FILE ,
                                                                            "stage" : $STAGE
                                                                        }' > "$DIRECTORY/flag.json"
                                                                    fi
                                                                    if [[ -v STATUS ]]
                                                                    then
                                                                        exit "$STATUS"
                                                                    else
                                                                        exit "$EXIT_CODE"
                                                                    fi
                                                                }
                                                                trap cleanup EXIT
                                                                ARGUMENTS_JSON="$( jq --null-input --args --sort-keys '$ARGS.positional' "$@" )" || exit "$ARGUMENTS_EXIT_CODE"
                                                                readonly ARGUMENTS_JSON
                                                                if [[ -t 0 ]]
                                                                then
                                                                    HAS_STANDARD_INPUT=false
                                                                    readonly HAS_STANDARD_INPUT
                                                                    touch "$DIRECTORY/standard-input"
                                                                    if failure "$@" > "$DIRECTORY/standard-output" 2> "$DIRECTORY/standard-error"
                                                                    then
                                                                        STATUS="$?"
                                                                        readonly STATUS
                                                                    else
                                                                        STATUS="$?"
                                                                        readonly STATUS
                                                                    fi
                                                                elif [[ -e /proc/self/fd/0 ]]
                                                                then
                                                                    HAS_STANDARD_INPUT=true
                                                                    readonly HAS_STANDARD_INPUT
                                                                    cat <&0 > "$DIRECTORY/standard-input"
                                                                    if failure "$@" < "$DIRECTORY/standard-input" > "$DIRECTORY/standard-output" 2> "$DIRECTORY/standard-error"
                                                                    then
                                                                        STATUS="$?"
                                                                        readonly STATUS
                                                                    else
                                                                        STATUS="$?"
                                                                        readonly STATUS
                                                                    fi
                                                                else
                                                                    HAS_STANDARD_INPUT=false
                                                                    readonly HAS_STANDARD_INPUT
                                                                    touch "$DIRECTORY/standard-input"
                                                                    if failure "$@" < "$DIRECTORY/standard-input" > "$DIRECTORY/standard-output" 2> "$DIRECTORY/standard-error"
                                                                    then
                                                                        STATUS="$?"
                                                                        readonly STATUS
                                                                    else
                                                                        STATUS="$?"
                                                                        readonly STATUS
                                                                    fi
                                                                fi
                                                                INVOCATIONS="$( jq '.' "$INVOCATIONS_FILE" )" || exit "$INVOCATIONS_EXIT_CODE"
                                                                readonly INVOCATIONS
                                                                STANDARD_ERROR="$( jq '.' "$DIRECTORY/standard-error" )" || exit "$STANDARD_ERROR_EXIT_CODE"
                                                                readonly STANDARD_ERROR
                                                                if ! jq \
                                                                    --null-input \
                                                                    --exit-status \
                                                                    --sort-keys \
                                                                    --argjson ARGUMENTS "$ARGUMENTS_JSON" \
                                                                    --argjson HAS_STANDARD_INPUT "$HAS_STANDARD_INPUT" \
                                                                    --argjson INVOCATIONS "$INVOCATIONS" \
                                                                    --rawfile STANDARD_INPUT "$DIRECTORY/standard-input" \
                                                                    --argjson STANDARD_ERROR "$STANDARD_ERROR" \
                                                                    --rawfile STANDARD_OUTPUT "$DIRECTORY/standard-output" \
                                                                    --argjson STATUS "$STATUS" \
                                                                    '
                                                                        {
                                                                            "arguments" : $ARGUMENTS ,
                                                                            "standard-error" : $STANDARD_ERROR ,
                                                                            "standard-input" : ( if $HAS_STANDARD_INPUT then $STANDARD_INPUT else null end ) ,
                                                                            "standard-output" : $STANDARD_OUTPUT ,
                                                                            "status" : $STATUS
                                                                        } as $observed | any($INVOCATIONS[]; . == $observed)
                                                                    '
                                                                then
                                                                    jq \
                                                                    --null-input \
                                                                    --sort-keys \
                                                                    --argjson ARGUMENTS "$ARGUMENTS_JSON" \
                                                                    --argjson HAS_STANDARD_INPUT "$HAS_STANDARD_INPUT" \
                                                                    --argjson "INVOCATIONS" "$INVOCATIONS" \
                                                                    --arg STAGE main \
                                                                    --rawfile STANDARD_INPUT "$DIRECTORY/standard-input" \
                                                                    --argjson STANDARD_ERROR "$STANDARD_ERROR" \
                                                                    --rawfile STANDARD_OUTPUT "$DIRECTORY/standard-output" \
                                                                    --argjson STATUS "$STATUS" \
                                                                    '{
                                                                        "invocations" : $INVOCATIONS ,
                                                                        "stage" : $STAGE ,
                                                                        "target" :
                                                                            {
                                                                                "arguments" : $ARGUMENTS ,
                                                                                "standard-output" : $STANDARD_OUTPUT ,
                                                                                "standard-error" : $STANDARD_ERROR ,
                                                                                "standard-input" : ( if $HAS_STANDARD_INPUT then $STANDARD_INPUT else null end ) ,
                                                                                "status" : $STATUS
                                                                            }
                                                                    }' > "$DIRECTORY/flag.json"
                                                                fi
                                                            '' ;
                                                    } ;
                                            implementation =
                                                pkgs.writeShellApplication
                                                    {
                                                        name = "failure" ;
                                                        runtimeEnv = { PLANNED_EXIT_CODE = builtins.toString config.inputs.errors.planned ; } ;
                                                        runtimeInputs = [ config.inputs.packages.coreutils config.inputs.packages.jq ] ;
                                                        text =
                                                            ''
                                                                readonly PLANNED_EXIT_CODE
                                                                if [[ -t 0 ]]
                                                                then
                                                                    jq --null-input --args --sort-keys '{ "arguments" : $ARGS.positional }' "$@" >&2
                                                                else
                                                                    jq --args --raw-input --slurp --sort-keys '{ "arguments" : $ARGS.positional , "standard-input" : . }' "$@" >&2
                                                                fi
                                                                exit "$PLANNED_EXIT_CODE"
                                                            '' ;
                                                    } ;
                                            in if config.inputs.check == null then implementation else check ;
                                    key = "2528657388471788" ;
                                    options =
                                        {
                                            inputs =
                                                {
                                                    check =
                                                        lib.mkOption
                                                            {
                                                                type =
                                                                    let
                                                                        type =
                                                                            lib.types.submodule
                                                                                {
                                                                                    options =
                                                                                        {
                                                                                            directory = lib.mkOption { type = lib.types.str ; } ;
                                                                                            errors =
                                                                                                {
                                                                                                    arguments = lib.mkOption { type = lib.types.ints.between 210 232 ; } ;
                                                                                                    invocations = lib.mkOption { type = lib.types.ints.between 233 255 ; } ;
                                                                                                    standard-error = lib.mkOption { type = lib.types.ints.between 187 209 ; } ;
                                                                                                } ;
                                                                                            invocations =
                                                                                                lib.mkOption
                                                                                                    {
                                                                                                        type =
                                                                                                            let
                                                                                                                type =
                                                                                                                    lib.types.submodule
                                                                                                                        {
                                                                                                                            options =
                                                                                                                                {
                                                                                                                                    arguments = lib.mkOption { type = lib.types.listOf lib.types.str ; } ;
                                                                                                                                    standard-error = lib.mkOption { type = lib.types.str ; } ;
                                                                                                                                    standard-input = lib.mkOption { type = lib.types.nullOr lib.types.str ; } ;
                                                                                                                                } ;
                                                                                                                        } ;
                                                                                                                in
                                                                                                                    lib.types.addCheck
                                                                                                                        ( lib.types.listOf type )
                                                                                                                        (
                                                                                                                            invocations :
                                                                                                                                builtins.length invocations ==
                                                                                                                                    builtins.length
                                                                                                                                        (
                                                                                                                                            lib.unique
                                                                                                                                                (
                                                                                                                                                    builtins.map
                                                                                                                                                        (
                                                                                                                                                            invocation :
                                                                                                                                                                {
                                                                                                                                                                    inherit ( invocation ) arguments standard-input ;
                                                                                                                                                                }
                                                                                                                                                        )
                                                                                                                                                        invocations
                                                                                                                                                )
                                                                                                                                        )
                                                                                                                        ) ;
                                                                                                    } ;
                                                                                            packages =
                                                                                                {
                                                                                                    coreutils = lib.mkOption { type = lib.types.package ; } ;
                                                                                                    jq = lib.mkOption { type = lib.types.package ; } ;
                                                                                                } ;
                                                                                        } ;
                                                                                } ;
                                                                        in lib.types.nullOr type ;
                                                            } ;
                                                    errors =
                                                        {
                                                            planned = lib.mkOption { type = lib.types.ints.between 141 163 ; } ;
                                                        } ;
                                                    packages =
                                                        {
                                                            coreutils = lib.mkOption { type = lib.types.package ; } ;
                                                            jq = lib.mkOption { type = lib.types.package ; } ;
                                                        } ;
                                                } ;
                                            output = lib.mkOption { readOnly = true ; type = lib.types.package ; } ;
                                        } ;
                                } ;
                        user =
                            { config , lib , pkgs , ... } :
                                {
                                    config.output =
                                        let
                                            eval =
                                                lib.evalModules
                                                    {
                                                        specialArgs = { inherit pkgs ; } ;
                                                        modules =
                                                            [
                                                                implementation
                                                                (
                                                                    { ... } :
                                                                        {
                                                                            config.inputs =
                                                                                {
                                                                                    check = null ;
                                                                                    errors = config.inputs.errors ;
                                                                                    packages = config.inputs.packages ;
                                                                                } ;
                                                                        }
                                                                )
                                                            ] ;
                                                    } ;
                                            in eval.config.output ;
                                    key = "8517431413735439" ;
                                    options =
                                        {
                                            inputs =
                                                {
                                                    errors =
                                                        lib.mkOption
                                                            {
                                                                type =
                                                                    {
                                                                        planned = lib.mkOption { default = 158 ; type = lib.types.ints.between 141 163 ; } ;
                                                                    } ;
                                                            } ;
                                                    packages =
                                                        {
                                                            coreutils = lib.mkOption { default = pkgs.coreutils ; type = lib.types.package ; } ;
                                                            jq = lib.mkOption { default = pkgs.jq ; type = lib.types.package ; } ;
                                                        } ;
                                                } ;
                                            output = lib.mkOption { readOnly = true ; type = lib.types.package ; } ;
                                        } ;
                                } ;
                        in
                            {
                                check = check ;
                                checks = checks ;
                                implementation = implementation ;
                                user = user ;
                            } ;
            } ;
}
