function jPlayer(url) {
    window.playerType = 'jessibuca'
    // https://github.com/langhuihui/jessibuca/blob/v3/demo/document.md
    window.player = null
    const ele = document.getElementById('video-player')
    const resetPlayer = async (options) => {
        await new Promise(resolve => {
            if (player !== null) {
                player.destroy().then(() => {
                    createVideoPlayer(options, true, true)
                    resolve()
                })
            } else {
                createVideoPlayer({}, true, false)
                resolve()
            }
        })
    }

    const createVideoPlayer = (options = {}, loading = false, isReplay = false) => {
        player = new window.SkeyePlayerPro(
            Object.assign(
                {},
                {
                    container: ele,
                    videoBuffer: 0.1,
                    videoBufferDelay: 0.2,
                    decoder: './js/jessibuca/decoder-pro.js',
                    isResize: false,
                    text: '',
                    loadingText: '加载中',
                    debug: false,
                    debugLevel: 'debug',
                    useMSE: true,
                    decoderErrorAutoWasm: true,
                    useSIMD: true,
                    useWCS: false,
                    useMThreading: true,
                    showBandwidth: false, // 显示网速
                    showPerformance: false, // 显示性能
                    // 是否开启声音
                    hasAudio: true,
                    controlAutoHide: true, // 控制栏
                    operateBtns: {
                        fullscreen: true, // 全屏按钮
                        screenshot: true, // 快照截图按钮
                        play: true, // 播放按钮
                        audio: true, // 音频按钮
                        ptz: false, // 云台控制按钮
                        quality: false, // 视频清晰度按钮
                        performance: true, // 性能按钮
                        record: true // 录像按钮
                    },
                    timeout: 10,
                    audioEngine: 'worklet',
                    qualityConfig: [ '普清', '高清', '超清', '4K', '8K' ],
                    forceNoOffscreen: true,
                    isNotMute: false,
                    ptzClickType: 'mouseDownAndUp',
                    ptzZoomShow: true,
                    ptzMoreArrowShow: true,
                    ptzApertureShow: true,
                    ptzFocusShow: true,
                    useCanvasRender: false,
                    useWebGPU: false,
                    demuxUseWorker: false,
                    controlHtml: '',
                    pauseAndNextPlayUseLastFrameShow: true, // 重播使用上一帧显示
                    replayUseLastFrameShow: true, // 重播显示loading
                    replayShowLoadingIcon: false,
                    loadingIcon: loading,
                    mseDecoderUseWorker: true, // 播放开始加载超时
                    loadingTimeout: 10,
                    loadingTimeoutReplay: true,
                    loadingTimeoutReplayTimes: -1, // 播放过程中超时
                    heartTimeout: 10,
                    heartTimeoutReplay: true,
                    heartTimeoutReplayUseLastFrameShow: true,
                    heartTimeoutReplayTimes: -1,
                    streamErrorReplay: true,
                    streamErrorReplayDelayTime: 5, // 延迟1s去触发播放。
                    streamEndReplay: true,
                    streamEndReplayDelayTime: 5, // 延迟1s去触发播放。
                    websocket1006ErrorReplay: true,
                    websocket1006ErrorReplayDelayTime: 1,
                    networkDisconnectReplay: true,
                    playFailedAndPausedShowPlayBtn: false,
                    supportHls265: true // 启动新的解码器
                },
                options
            )
        )

        // player.on('start', onCompletion)
        const videoEle = player.$container.querySelector('video')
        videoEle.setAttribute('playsinline', 'true')
        videoEle.setAttribute('webkit-playsinline', 'true')
        videoEle.setAttribute('x5-video-player-type', 'h5')

        player.on('playFailedAndPaused', (error, options, msg) => {
            player.showErrorMessageTips('播放异常：' + error)
            player.showErrorMessageTips('msg：' + msg)
            resetPlayer(options).then(() => {
                //  延迟重连
                setTimeout(() => {
                    if (url !== '') {
                        player.play(url).then(() => {
                            console.log('play success')
                        }).catch(e => {
                            console.log('play error', e)
                        })
                    } else {
                        player.showErrorMessageTips('播放地址不能为空')
                    }
                }, 3 * 1000)
            })
        })

        if (url !== '') {
            if (!isReplay) {
                player.play(url)
            }
        } else {
            player.showErrorMessageTips('播放地址不能为空')
        }
    }

    createVideoPlayer()
}

function lPlayer(url) {
    window.playerType = 'live'
    const ele = document.getElementById('video-player')
    ele.innerHTML = `<live-player
        video-url="${ url }"
        stretch="true"
        fluent="true"
        autoplay="true"
        hide-big-play-button="true"
        live="true"
        aspect="fullscreen"
        id="live-player"
    />`

    const player = document.getElementById('live-player')
    // player.addEventListener('play', onCompletion)
}


