(script-fu-register
    "script-fu-filigrane"
    "Filigrane"
    "Creates a filigrane over the current document, for every page of it"
    "BabyBinks"
    "License MIT"
    "06/08/2025"
    ""
    SF-IMAGE      "Image"     0
    SF-STRING     "Text"      "Filigrane"
    SF-FONT       "Font"      "Charter"
    SF-ADJUSTMENT "Font Size" '(50 1 1000 1 10 0 1)
    SF-TOGGLE     "Dense"     TRUE
    SF-COLOR      "Color"     '(0 0 0)
)
(script-fu-menu-register "script-fu-filigrane" "<Image>/Image")

(define (script-fu-filigrane inImage inText inFont inFontSize inDense inColor)
    (let*
        (
            (theImageWidth 10)
            (theImageHeight 10)
            (theImage (car
                (gimp-image-new theImageWidth theImageHeight RGB)
            ))
            (theText)
            (theFontHeight)
            (theFontWidth)
            (theOffsetY)
            (theOffsetX)
            (theLayer (car
                (gimp-layer-new theImage theImageWidth theImageHeight RGBA-IMAGE "layer 1" 100 LAYER-MODE-NORMAL)
            ))
            (theNewLayer)
            (theSecondLayer)
        )

        (gimp-image-insert-layer theImage theLayer 0 0)
        
        (define width (car (gimp-image-width inImage)))
        (define height (car (gimp-image-height inImage)))

        (if (< width height)
            (begin
                (define wratio 3)
                (define hratio 5)
            )
            (begin
                (define wratio 5)
                (define hratio 5)
            )
        )

        (set! theImageWidth (/ width wratio))
        (set! theImageHeight (/ height hratio))

        (gimp-image-resize theImage theImageWidth theImageHeight 0 0)

        (set! theText (car
            (gimp-text-fontname theImage theLayer 0 0 inText 0 TRUE inFontSize PIXELS inFont)
        ))
        (gimp-floating-sel-to-layer theText)
        (set! theFontHeight (car (gimp-drawable-height theText)))
        (set! theFontWidth (car (gimp-drawable-width theText)))

        (set! theOffsetY (- (/ theImageHeight 2) (/ theFontHeight 2)))
        (set! theOffsetX (- (/ theImageWidth 2) (/ theFontWidth 2)))
        
        (gimp-layer-set-offsets theText theOffsetX theOffsetY)
        (define theta (atan theImageHeight theImageWidth))
        (gimp-item-transform-rotate theText (- 0 theta) TRUE (/ theImageWidth 2) (/ theImageHeight 2))
        (script-fu-drop-shadow theImage theText 0 0 15 inColor 200 0)

        (set! theNewLayer (car (gimp-image-merge-visible-layers theImage 1)))
        (gimp-layer-resize theNewLayer theImageWidth theImageHeight 0 0)

        (set! theSecondLayer (car (gimp-layer-copy theNewLayer TRUE)))
        (gimp-image-insert-layer theImage theSecondLayer 0 0)
        (gimp-drawable-offset theSecondLayer TRUE 1 (/ theImageWidth 2) (/ theImageHeight 2))

        (if (not (= inDense TRUE))
            (gimp-drawable-set-visible theNewLayer FALSE)
        )
        (gimp-edit-copy-visible theImage)

        (gimp-context-set-opacity 80)
        (gimp-context-set-pattern "Clipboard Image")

        (define result (gimp-image-get-layers inImage))
        (define theNumberLayers (car result))
        (define theListLayers (cadr result))
        (define i 0)
        (while (< i theNumberLayers)
            (define currentLayer (vector-ref theListLayers i))
            (gimp-drawable-edit-fill currentLayer 4)
            (gimp-drawable-update currentLayer 0 0 (car (gimp-drawable-width currentLayer)) (car (gimp-drawable-height currentLayer)))
            (set! i (+ i 1))
        )

        (gimp-displays-flush)
    )
)