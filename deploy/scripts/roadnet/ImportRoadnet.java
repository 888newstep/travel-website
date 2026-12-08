import com.graphhopper.GraphHopper;
import com.graphhopper.config.CHProfile;
import com.graphhopper.config.Profile;
import com.graphhopper.json.Statement;
import com.graphhopper.util.CustomModel;

/**
 * 离线 OSM 导入：在开发机把 PBF 转成 GraphHopper 图缓存，再整体上传到服务器。
 *
 * 服务器只有 7.7G 内存且已跑 6 个服务，导入峰值内存（1G+）会挤压其它服务，
 * 而"加载已有图缓存"的内存峰值明显低一档，所以导入放在本地做。
 *
 * 用法：java -Xmx1600m -cp "target/classes;$(cat cp.txt)" ImportRoadnet <pbf> <graph-cache>
 */
public class ImportRoadnet {

    public static void main(String[] args) throws Exception {
        if (args.length < 2) {
            System.err.println("用法: ImportRoadnet <pbf> <graph-cache>");
            System.exit(1);
        }
        String osmPath = args[0];
        String graphCache = args[1];
        long start = System.currentTimeMillis();

        GraphHopper hopper = new GraphHopper();
        hopper.setOSMFile(osmPath);
        hopper.setGraphHopperLocation(graphCache);
        // 与 RoadNetworkService 保持一致：custom model + road_access 编码值
        hopper.setEncodedValuesString("road_access, car_average_speed");
        CustomModel carModel = new CustomModel();
        carModel.addToSpeed(Statement.If("true", Statement.Op.LIMIT, "car_average_speed"));
        carModel.addToPriority(Statement.If("road_access == DESTINATION", Statement.Op.MULTIPLY, "0"));
        carModel.addToPriority(Statement.Else(Statement.Op.MULTIPLY, "1"));
        hopper.setProfiles(new Profile("car").setCustomModel(carModel));
        hopper.getCHPreparationHandler().setCHProfiles(new CHProfile("car"));

        hopper.importOrLoad();
        System.out.println("导入完成: nodes=" + hopper.getBaseGraph().getNodes()
                + ", edges=" + hopper.getBaseGraph().getEdges()
                + ", 耗时 " + ((System.currentTimeMillis() - start) / 1000) + " s");
        System.out.println("堆峰值: " + (Runtime.getRuntime().totalMemory() / 1024 / 1024) + " MB 已分配");
        hopper.close();
    }
}
