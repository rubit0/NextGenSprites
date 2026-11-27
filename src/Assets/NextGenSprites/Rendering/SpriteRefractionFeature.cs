using UnityEngine;
using UnityEngine.Rendering;
using UnityEngine.Rendering.RenderGraphModule;
using UnityEngine.Rendering.RenderGraphModule.Util;
using UnityEngine.Rendering.Universal;

namespace NextGenSprites
{
    public sealed class SpriteRefractionFeature : ScriptableRendererFeature
    {
        [SerializeField, Tooltip("Transparent render queue that starts a second capture. Zero shares one capture.")]
        private int secondCaptureQueue;

        private RefractionPass pass;

        public override void Create()
        {
            pass = new RefractionPass(secondCaptureQueue)
            {
                renderPassEvent = RenderPassEvent.AfterRenderingTransparents,
                requiresIntermediateTexture = true
            };
        }

        public override void AddRenderPasses(ScriptableRenderer renderer, ref RenderingData renderingData)
        {
            var camera = renderingData.cameraData.camera;
            if (camera.cameraType != CameraType.Game && camera.cameraType != CameraType.SceneView)
                return;

            if (!camera.TryGetComponent<SkipSpriteRefraction>(out var skip) || !skip.isActiveAndEnabled)
                renderer.EnqueuePass(pass);
        }

        private sealed class RefractionPass : ScriptableRenderPass
        {
            private static readonly int SceneColor = Shader.PropertyToID("_NGSSceneColor");
            private static readonly ShaderTagId RefractionTag = new ShaderTagId("NextGenSpritesRefraction");

            private readonly int secondCaptureQueue;

            public RefractionPass(int secondCaptureQueue)
            {
                this.secondCaptureQueue = secondCaptureQueue;
            }

            private sealed class PassData
            {
                public RendererListHandle Sprites;
            }

            public override void RecordRenderGraph(RenderGraph graph, ContextContainer frame)
            {
                var queues = RenderQueueRange.transparent;
                if (secondCaptureQueue > queues.lowerBound && secondCaptureQueue <= queues.upperBound)
                {
                    RecordCapture(graph, frame, new RenderQueueRange(queues.lowerBound, secondCaptureQueue - 1));
                    queues = new RenderQueueRange(secondCaptureQueue, queues.upperBound);
                }

                RecordCapture(graph, frame, queues);
            }

            private static void RecordCapture(RenderGraph graph, ContextContainer frame, RenderQueueRange queues)
            {
                var resources = frame.Get<UniversalResourceData>();
                var rendering = frame.Get<UniversalRenderingData>();
                var camera = frame.Get<UniversalCameraData>();
                var lights = frame.Get<UniversalLightData>();
                var activeColor = resources.activeColorTexture;

                var drawing = RenderingUtils.CreateDrawingSettings(
                    RefractionTag, rendering, camera, lights, SortingCriteria.CommonTransparent);
                var filtering = new FilteringSettings(queues);
                var sprites = graph.CreateRendererList(new RendererListParams(rendering.cullResults, drawing, filtering));

                var descriptor = graph.GetTextureDesc(activeColor);
                descriptor.name = "_NGSSceneColor";
                descriptor.msaaSamples = MSAASamples.None;
                descriptor.bindTextureMS = false;
                descriptor.clearBuffer = false;
                var sceneColor = graph.CreateTexture(descriptor);

                using (var copy = graph.AddBlitPass(activeColor, sceneColor, Vector2.one, Vector2.zero,
                           returnBuilder: true, passName: "NextGenSprites capture scene color"))
                {
                    copy.SetGlobalTextureAfterPass(sceneColor, SceneColor);
                }

                using var draw = graph.AddRasterRenderPass<PassData>("NextGenSprites draw refraction", out var data);
                data.Sprites = sprites;
                draw.UseRendererList(sprites);
                draw.UseGlobalTexture(SceneColor);
                draw.SetRenderAttachment(activeColor, 0, AccessFlags.ReadWrite);
                if (resources.activeDepthTexture.IsValid())
                    draw.SetRenderAttachmentDepth(resources.activeDepthTexture, AccessFlags.Read);
                draw.SetRenderFunc(static (PassData state, RasterGraphContext context) =>
                    context.cmd.DrawRendererList(state.Sprites));
            }
        }
    }
}
